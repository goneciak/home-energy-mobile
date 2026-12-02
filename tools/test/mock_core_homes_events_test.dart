import 'dart:io';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_tools/mock_core.dart';
import 'package:test/test.dart';

/// Device events and the members of a home, read and changed through the real
/// client with strict decoding.
void main() {
  final root = findRepoRoot(from: Directory.current);
  final fixtures = MockCoreFixtures.load(
    resolveFixturesDir(fixturesRoot(root), readBackendRef(root)),
  );
  const boilerId = 'b0b0b0b0-0000-4000-8000-0000000000b1';
  const email = 'dev@gihome.test';
  const first = MockCore.defaultHomeId;
  const second = MockCore.secondHomeId;

  late MockCore core;
  late MockCoreServer server;
  late GiCoreClient client;

  Future<void> start({MockCoreMode? mode}) async {
    core = MockCore(
      fixtures: fixtures,
      now: () => DateTime.utc(2026, 11, 19, 12),
      shadowBoiler: true,
      mode: mode ?? MockCoreMode.current,
      homes: MockCore.twoHomes(fixtures),
    );
    server = await MockCoreServer.start(core: core, port: 0, log: (_) {});
    client = GiCoreClient.create(
      address: ApplianceAddress.parse(server.baseUrl),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '0.0.0', platform: 'test'),
      decodeMode: DecodeMode.strict,
    );
    await client.login(email: email, password: 'x');
  }

  /// An access token for requests that bypass the typed client.
  Future<String> rawToken() async {
    final raw = await core.answer(
      'POST',
      Uri.parse('${server.baseUrl}/api/v1/auth/login'),
      headers: {'content-type': 'application/json'},
      body: '{"email":"$email","password":"x"}',
    );
    return RegExp('"accessToken":"([^"]+)"').firstMatch(raw.body)![1]!;
  }

  tearDown(() async {
    await client.close();
    await server.close();
  });

  group('device events', () {
    test('the boiler has more events than a first page', () async {
      await start();

      final page = await client.deviceEvents(boilerId);
      final all = await client.deviceEvents(boilerId, limit: 250);

      expect(page.events, hasLength(100));
      expect(all.events, hasLength(160));
      expect(all.events.first.sourceEventId, '160');
      expect(all.events.last.sourceEventId, '1');
      expect(
        page.events.first.receivedAt.isAfter(page.events.last.receivedAt),
        isTrue,
      );
    });

    test('another device has a short journal', () async {
      await start();
      final other = (await client.devices()).items.first.id;

      final events = await client.deviceEvents(other, limit: 500);

      expect(events.events, hasLength(12));
      expect(events.deviceId, other);
    });

    test('an unknown device is DEVICE_NOT_FOUND', () async {
      await start();

      await expectLater(
        client.deviceEvents('00000000-0000-4000-8000-000000000999'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('a legacy GI Core has no such route', () async {
      await start(mode: MockCoreMode.legacy);

      await expectLater(
        client.deviceEvents(boilerId),
        throwsA(isA<RouteAbsentFailure>()),
      );
    });

    test('a limit outside 1-500 is a validation failure', () async {
      await start();
      final token = await rawToken();

      final response = await core.answer(
        'GET',
        Uri.parse('${server.baseUrl}/api/v1/devices/$boilerId/events?limit=0'),
        headers: {'authorization': 'Bearer $token'},
      );

      expect(response.status, 400);
    });
  });

  group('members', () {
    test('an owner lists the members, themselves included', () async {
      await start();

      final members = await client.homeMembers(first);

      expect(members.map((m) => m.role), [
        HomeRole.owner,
        HomeRole.member,
        HomeRole.viewer,
      ]);
      expect(members.first.email, email);
      expect(members[1].fullName, 'Anna Kowalska');
    });

    test(
      'a viewer may not read them, a stranger does not see the home',
      () async {
        await start();
        core
          ..setMembership(email, first, HomeRole.viewer)
          ..setMembership(email, second, null);

        await expectLater(
          client.homeMembers(first),
          throwsA(isA<ForbiddenFailure>()),
        );
        await expectLater(
          client.homeMembers(second),
          throwsA(isA<NotFoundFailure>()),
        );
      },
    );

    test('an owner changes a role, but not past the last owner', () async {
      await start();
      final self = (await client.homeMembers(first)).first.userId;
      final other = (await client.homeMembers(first))[1].userId;

      await client.changeMemberRole(first, other, HomeRole.viewer);
      expect((await client.homeMembers(first))[1].role, HomeRole.viewer);
      await expectLater(
        client.changeMemberRole(first, self, HomeRole.member),
        throwsA(
          isA<DomainFailure>().having((f) => f.code, 'code', 'LAST_OWNER'),
        ),
      );
      await client.changeMemberRole(first, other, HomeRole.owner);
      await client.changeMemberRole(first, self, HomeRole.member);
      await expectLater(
        client.homeMembers(first),
        throwsA(isA<ForbiddenFailure>()),
      );
    });

    test('an unknown member is MEMBER_NOT_FOUND', () async {
      await start();

      await expectLater(
        client.changeMemberRole(first, 'nobody', HomeRole.member),
        throwsA(
          isA<NotFoundFailure>().having(
            (f) => f.code,
            'code',
            'MEMBER_NOT_FOUND',
          ),
        ),
      );
      await expectLater(
        client.removeMember(first, 'nobody'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('an owner removes a member; the last owner cannot leave', () async {
      await start();
      final members = await client.homeMembers(first);

      await client.removeMember(first, members[1].userId);
      expect(await client.homeMembers(first), hasLength(2));
      await expectLater(
        client.removeMember(first, members.first.userId),
        throwsA(
          isA<DomainFailure>().having((f) => f.code, 'code', 'LAST_OWNER'),
        ),
      );
    });

    test('a member leaves a home and it is gone from the list', () async {
      await start();
      final self = (await client.homeMembers(first)).first.userId;
      core.setMembership(email, second, HomeRole.viewer);

      await client.removeMember(second, self);

      expect((await client.homes()).map((h) => h.id), [first]);
      await expectLater(
        client.removeMember(second, self),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('a member may not remove another one', () async {
      await start();
      core.setMembership(email, first, HomeRole.member);

      await expectLater(
        client.removeMember(first, 'mock-member-$first'),
        throwsA(isA<ForbiddenFailure>()),
      );
    });

    test(
      'a role outside OWNER, MEMBER, VIEWER is a validation failure',
      () async {
        await start();
        final other = (await client.homeMembers(first))[1].userId;
        final token = await rawToken();

        final response = await core.answer(
          'PUT',
          Uri.parse(
            '${server.baseUrl}/api/v1/homes/$first/members/$other/role',
          ),
          headers: {
            'content-type': 'application/json',
            'authorization': 'Bearer $token',
          },
          body: '{"role":"SERVICE"}',
        );

        expect(response.status, 400);
      },
    );
  });

  group('invitations', () {
    test('a token joins the home once', () async {
      await start();
      core
        ..setMembership(email, second, null)
        ..invitations['TOKEN'] = (homeId: second, role: HomeRole.member);

      final accepted = await client.acceptInvitation('TOKEN');

      expect(accepted.homeId, second);
      expect(accepted.role, HomeRole.member);
      expect((await client.homes()).map((h) => h.id), contains(second));
      await expectLater(
        client.acceptInvitation('TOKEN'),
        throwsA(
          isA<NotFoundFailure>().having(
            (f) => f.code,
            'code',
            'INVITE_INVALID',
          ),
        ),
      );
    });

    test('an existing membership is never downgraded', () async {
      await start();
      core.invitations['TOKEN'] = (homeId: first, role: HomeRole.viewer);

      final accepted = await client.acceptInvitation('TOKEN');

      expect(accepted.role, HomeRole.owner);
    });

    test('an unknown token is INVITE_INVALID', () async {
      await start();

      await expectLater(
        client.acceptInvitation('nope'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
