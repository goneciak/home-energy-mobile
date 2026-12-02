import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';

const _deviceId = '00000000-0000-4000-8000-0000000000b1';
const _homeId = '0a93048f-1c17-495f-9d0e-19b200f5651a';
const _userId = '00000000-0000-4000-8000-0000000000a2';

void main() {
  late FakeCore core;
  late GiCoreClient client;

  setUp(() async {
    core = FakeCore();
    client = testClient(core, decodeMode: DecodeMode.strict);
    core.on(
      'POST',
      '/auth/login',
      (_) => FakeResponse.json(
        loginBody(),
        headers: {
          'set-cookie': [setCookieFor(testCookieValue1)],
        },
      ),
    );
    await client.login(email: 'a@b.c', password: 'pw');
  });

  tearDown(() => client.close());

  test('the new endpoints are catalogued for any instance role', () {
    for (final endpoint in [
      GiEndpoints.deviceEvents,
      GiEndpoints.homeMembers,
      GiEndpoints.invitationAccept,
      GiEndpoints.memberRoleChange,
      GiEndpoints.memberRemove,
    ]) {
      expect(endpoint.addedIn, homesBackendRef, reason: endpoint.id);
      for (final role in UserRole.values.where((r) => r != UserRole.unknown)) {
        expect(endpoint.allows(role), isTrue, reason: endpoint.id);
      }
    }
    expect(GiEndpoints.deviceEvents.isIdempotent, isTrue);
    expect(GiEndpoints.homeMembers.isIdempotent, isTrue);
    expect(GiEndpoints.invitationAccept.isIdempotent, isFalse);
  });

  group('device events', () {
    const path = '/devices/$_deviceId/events';

    test('decodes the journal as sent, newest first', () async {
      core.on(
        'GET',
        path,
        (_) => FakeResponse.json(
          fixtureJson(
            'DeviceEventsController_list/events_handwritten.json',
            ref: homesBackendRef,
          ),
        ),
      );

      final events = await client.deviceEvents(
        _deviceId,
        limit: 250,
        severity: 'WARNING',
        module: 'SENSORS',
      );

      expect(events.deviceId, _deviceId);
      expect(events.events.map((e) => e.sourceEventId), ['42', '41', '40']);
      expect(events.events.first.code, 'SENSOR_TIMEOUT');
      expect(events.events.first.receivedAt, DateTime.utc(2026, 1, 2, 8));
      expect(events.events.last.payloadHex, isNull);
      expect(events.events[1].severity, 'INFO');
      final query = core.requestsTo('GET', path).single.options.queryParameters;
      expect(query, {'limit': 250, 'severity': 'WARNING', 'module': 'SENSORS'});
    });

    test('an empty journal decodes to no events', () async {
      core.on(
        'GET',
        path,
        (_) => FakeResponse.json(
          fixtureJson(
            'DeviceEventsController_list/empty_handwritten.json',
            ref: homesBackendRef,
          ),
        ),
      );

      final events = await client.deviceEvents(_deviceId);

      expect(events.events, isEmpty);
      expect(core.requestsTo('GET', path).single.options.queryParameters, {
        'limit': 100,
      });
    });

    test('a limit outside 1-500 is refused before sending', () {
      expect(
        () => client.deviceEvents(_deviceId, limit: 501),
        throwsRangeError,
      );
      expect(() => client.deviceEvents(_deviceId, limit: 0), throwsRangeError);
      expect(core.requestsTo('GET', path), isEmpty);
    });

    test('a GI Core without the route is RouteAbsentFailure', () async {
      core.on(
        'GET',
        path,
        (_) => FakeResponse.json(
          fixtureJson(
            'BoilerConfigController_get/error_route_absent_handwritten.json',
          ),
          status: 404,
        ),
      );

      await expectLater(
        client.deviceEvents(_deviceId),
        throwsA(isA<RouteAbsentFailure>()),
      );
    });

    test('paging steps end at 500 and flag a full answer', () {
      expect(DeviceEventsPaging.nextLimit(100), 250);
      expect(DeviceEventsPaging.nextLimit(250), 500);
      expect(DeviceEventsPaging.nextLimit(500), isNull);
      expect(DeviceEventsPaging.mayBeTruncated(100, 100), isTrue);
      expect(DeviceEventsPaging.mayBeTruncated(99, 100), isFalse);
    });
  });

  group('home members', () {
    test('decodes members, unknown roles included', () async {
      core.on(
        'GET',
        '/homes/$_homeId/members',
        (_) => FakeResponse.json(
          fixtureJson(
            'HomesController_members/owner_handwritten.json',
            ref: homesBackendRef,
          ),
        ),
      );

      final members = await client.homeMembers(_homeId);

      expect(members.map((m) => m.role), [
        HomeRole.owner,
        HomeRole.viewer,
        HomeRole.service,
        HomeRole.unknown,
      ]);
      expect(members.first.fullName, 'Ola Owner');
      expect(members[1].fullName, isNull);
      expect(members[2].fullName, 'Serwis');
      expect(members[3].fullName, isNull);
      expect(members[1].email, 'viewer@example.test');
    });

    test('a refusal for a non-owner is ForbiddenFailure', () async {
      core.on(
        'GET',
        '/homes/$_homeId/members',
        (_) => FakeResponse.error(403, 'HOME_FORBIDDEN'),
      );

      await expectLater(
        client.homeMembers(_homeId),
        throwsA(isA<ForbiddenFailure>()),
      );
    });

    test('accepting sends the token in the body only', () async {
      core.on(
        'POST',
        '/homes/invitations/accept',
        (_) => FakeResponse.json(
          fixtureJson(
            'HomesController_accept/accepted_handwritten.json',
            ref: homesBackendRef,
          ),
        ),
      );

      final accepted = await client.acceptInvitation('secret-token');

      expect(accepted.homeId, _homeId);
      expect(accepted.role, HomeRole.member);
      final request = core
          .requestsTo('POST', '/homes/invitations/accept')
          .single;
      expect(request.json, {'token': 'secret-token'});
      expect(request.options.uri.toString(), isNot(contains('secret-token')));
    });

    test('an invalid invitation is a NotFoundFailure, sent once', () async {
      core.on(
        'POST',
        '/homes/invitations/accept',
        (_) => FakeResponse.json(
          fixtureJson(
            'HomesController_accept/invite_invalid_handwritten.json',
            ref: homesBackendRef,
          ),
          status: 404,
        ),
      );

      await expectLater(
        client.acceptInvitation('x'),
        throwsA(
          isA<NotFoundFailure>().having(
            (f) => f.code,
            'code',
            'INVITE_INVALID',
          ),
        ),
      );
      expect(
        core.requestsTo('POST', '/homes/invitations/accept'),
        hasLength(1),
      );
    });

    test('changing a role sends the wire name', () async {
      core.on(
        'PUT',
        '/homes/$_homeId/members/$_userId/role',
        (_) => FakeResponse.empty(),
      );

      await client.changeMemberRole(_homeId, _userId, HomeRole.viewer);

      expect(
        core
            .requestsTo('PUT', '/homes/$_homeId/members/$_userId/role')
            .single
            .json,
        {'role': 'VIEWER'},
      );
    });

    test('a role that cannot be given is refused before sending', () {
      expect(
        () => client.changeMemberRole(_homeId, _userId, HomeRole.service),
        throwsArgumentError,
      );
      expect(
        () => HomeMember.roleWireName(HomeRole.unknown),
        throwsArgumentError,
      );
      expect(HomeMember.roleWireName(HomeRole.owner), 'OWNER');
    });

    test('the last owner cannot be demoted or removed (409)', () async {
      core
        ..on(
          'PUT',
          '/homes/$_homeId/members/$_userId/role',
          (_) => FakeResponse.json(
            fixtureJson(
              'HomesController_role/last_owner_handwritten.json',
              ref: homesBackendRef,
            ),
            status: 409,
          ),
        )
        ..on(
          'DELETE',
          '/homes/$_homeId/members/$_userId',
          (_) => FakeResponse.json(
            fixtureJson(
              'HomesController_remove/last_owner_handwritten.json',
              ref: homesBackendRef,
            ),
            status: 409,
          ),
        );

      final matcher = throwsA(
        isA<DomainFailure>().having((f) => f.code, 'code', 'LAST_OWNER'),
      );
      await expectLater(
        client.changeMemberRole(_homeId, _userId, HomeRole.member),
        matcher,
      );
      await expectLater(client.removeMember(_homeId, _userId), matcher);
    });

    test('removing a member succeeds on 204 and is sent once', () async {
      core.on(
        'DELETE',
        '/homes/$_homeId/members/$_userId',
        (_) => FakeResponse.empty(),
      );

      await client.removeMember(_homeId, _userId);

      expect(
        core.requestsTo('DELETE', '/homes/$_homeId/members/$_userId'),
        hasLength(1),
      );
    });
  });
}
