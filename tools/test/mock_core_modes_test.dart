import 'dart:io';

import 'package:dio/dio.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_tools/mock_core.dart';
import 'package:test/test.dart';

/// The two GI Core generations of mock_core: cookie sessions without homes,
/// and mobile sessions with homes.
void main() {
  final root = findRepoRoot(from: Directory.current);
  final fixtures = MockCoreFixtures.load(
    resolveFixturesDir(fixturesRoot(root), readBackendRef(root)),
  );
  const email = 'dev@gihome.test';
  const first = MockCore.defaultHomeId;
  const second = MockCore.secondHomeId;

  late DateTime now;
  late MockCore core;
  late MockCoreServer server;
  late InMemoryTokenVault vault;
  late GiCoreClient client;
  late Dio raw;

  Future<void> start({MockCoreMode mode = MockCoreMode.current}) async {
    core = MockCore(
      fixtures: fixtures,
      now: () => now,
      mode: mode,
      homes: MockCore.twoHomes(fixtures),
    );
    server = await MockCoreServer.start(core: core, port: 0, testHooks: true);
    vault = InMemoryTokenVault();
    client = GiCoreClient.create(
      address: ApplianceAddress.parse(server.baseUrl),
      vault: vault,
      clientInfo: const ClientInfo(appVersion: '0.0.0', platform: 'test'),
      decodeMode: DecodeMode.strict,
    );
    raw = Dio(
      BaseOptions(
        baseUrl: '${server.baseUrl}/api/v1',
        validateStatus: (_) => true,
      ),
    );
    addTearDown(() async {
      await client.close();
      await server.close();
    });
  }

  setUp(() => now = DateTime.utc(2026, 12, 1, 12));

  Future<void> login() => client.login(email: email, password: 'x');

  Future<RefreshTransport> transport() async =>
      (await vault.read() as VaultPresent).credential.transport;

  Future<Response<Map<String, Object?>>> mobileLogin() => raw.post(
    '/auth/login',
    data: {'email': email, 'password': 'x'},
    options: Options(headers: {'x-gi-client': 'mobile'}),
  );

  Future<Response<Map<String, Object?>>> mobileRefresh(Object? token) =>
      raw.post(
        '/auth/refresh',
        data: {'refreshToken': token},
        options: Options(headers: {'x-gi-client': 'mobile'}),
      );

  /// A signed-in request as the wire sees it: status and error code (or body).
  Future<(int?, Object?)> call(
    String method,
    String path, {
    Object? body,
  }) async {
    final token = await client.session.accessToken();
    final response = await raw.request<Object?>(
      path,
      data: body,
      options: Options(
        method: method,
        headers: {'authorization': 'Bearer $token'},
      ),
    );
    final data = response.data;
    return (response.statusCode, data is Map ? data['code'] : data);
  }

  Future<void> hook(String name, Map<String, Object?> body) async {
    final response = await raw.post<Object?>(
      '${server.baseUrl}/__test/$name',
      data: body,
    );
    expect(response.statusCode, 204);
  }

  group('legacy', () {
    setUp(() => start(mode: MockCoreMode.legacy));

    test('ignores X-GI-Client and answers with the cookie', () async {
      final response = await mobileLogin();

      expect(response.data, isNot(contains('refreshToken')));
      expect(response.headers['set-cookie'], isNotEmpty);
      await login();
      expect(await transport(), RefreshTransport.cookie);
    });

    test('has no homes and refuses homeId', () async {
      await login();

      await client.discoverHomes();
      expect(client.homeSupport, HomeSupport.unsupported);
      expect(await call('GET', '/devices?homeId=$first'), (
        400,
        'VALIDATION_FAILED',
      ));
      expect(
        await call('POST', '/rooms', body: {'name': 'X', 'homeId': first}),
        (400, 'VALIDATION_FAILED'),
      );
      final devices = await client.devices();
      expect(devices.items.map((d) => d.homeId), everyElement(isNull));
    });

    test('an upgrade turns the stored cookie into a body token', () async {
      await login();
      await hook('mode', {'mode': 'current'});

      await client.session.ensureFresh(force: true);

      expect(await transport(), RefreshTransport.body);
      expect(core.activeSessions, 1);
    });
  });

  group('current: sessions', () {
    setUp(start);

    test('mobile login and refresh keep the token in the body', () async {
      final login = await mobileLogin();
      expect(login.headers['set-cookie'], isNull);
      final token = login.data!['refreshToken'];

      now = now.add(const Duration(days: 1));
      final next = await mobileRefresh(token);

      expect(next.headers['set-cookie'], isNull);
      expect(next.data!['refreshToken'], isNot(token));
      expect(
        next.data!['refreshExpiresIn'],
        const Duration(days: 29).inSeconds,
      );
    });

    test(
      'the previous token revokes the session, an older one does not',
      () async {
        final one = (await mobileLogin()).data!['refreshToken'];
        final two = (await mobileRefresh(one)).data!['refreshToken'];
        final three = (await mobileRefresh(two)).data!['refreshToken'];

        expect(
          (await mobileRefresh(one)).data!['code'],
          'AUTH_REFRESH_TOKEN_INVALID',
        );
        expect(core.activeSessions, 1);
        expect(
          (await mobileRefresh(two)).data!['code'],
          'AUTH_REFRESH_TOKEN_REUSED',
        );
        expect(
          (await mobileRefresh(three)).data!['code'],
          'AUTH_SESSION_REVOKED',
        );
      },
    );

    test('a session ends 30 days after login', () async {
      final token = (await mobileLogin()).data!['refreshToken'];
      now = now.add(const Duration(days: 30));

      expect(
        (await mobileRefresh(token)).data!['code'],
        'AUTH_SESSION_REVOKED',
      );
    });

    test('the revocation hook ends the session', () async {
      await login();
      await hook('revoke-sessions', {'email': email});

      expect(core.activeSessions, 0);
      expect(await call('GET', '/rooms'), (401, 'AUTH_SESSION_REVOKED'));
    });
  });

  group('current: homes', () {
    setUp(() async {
      await start();
      await login();
      await client.discoverHomes();
    });

    test('lists the homes and narrows the lists by homeId', () async {
      expect(client.homeSupport, HomeSupport.supported);
      expect(await client.homes(), isNotNull);

      final all = await client.devices();
      final a = await client.devices(homeId: first);
      final b = await client.devices(homeId: second);
      expect(a.items.length + b.items.length, all.items.length);
      expect(b.items.single.homeId, second);
      expect((await client.rooms(homeId: second)).single.homeId, second);
      expect((await client.device(b.items.single.id)).homeId, second);
      expect(await client.automations(homeId: second), isEmpty);
    });

    test('environment reads need one home', () async {
      expect(await call('GET', '/weather/current'), (422, 'HOME_REQUIRED'));
      expect(await call('GET', '/solar/current?homeId=nope'), (
        404,
        'HOME_NOT_FOUND',
      ));
      expect((await call('GET', '/pv/forecast?homeId=$second')).$1, 200);
    });

    test('weather refresh: 201 for a home the account reads', () async {
      expect((await call('POST', '/weather/refresh?homeId=$second')).$1, 201);
      expect(await call('POST', '/weather/refresh'), (422, 'HOME_REQUIRED'));
    });

    test('a viewer reads, a member controls, only an owner manages', () async {
      final device = (await client.devices(homeId: second)).items.single.id;
      final room = (await client.rooms(homeId: second)).single.id;
      final rule = (await client.automations(homeId: first)).first.id;
      Future<(int?, Object?)> patch() =>
          call('PATCH', '/devices/$device', body: {'heatingSuspended': true});
      Future<(int?, Object?)> schedule() =>
          call('POST', '/devices/$device/schedules', body: <String, Object?>{});

      core.setMembership(email, second, HomeRole.viewer);
      expect((await call('GET', '/devices/$device')).$1, 200);
      expect(await schedule(), (403, 'HOME_FORBIDDEN'));
      expect(await patch(), (403, 'HOME_FORBIDDEN'));
      expect(await call('PATCH', '/rooms/$room', body: {'name': 'N'}), (
        403,
        'HOME_FORBIDDEN',
      ));

      core.setMembership(email, second, HomeRole.member);
      expect(await schedule(), (400, 'VALIDATION_FAILED'));
      expect(await patch(), (403, 'HOME_FORBIDDEN'));

      core.setMembership(email, first, HomeRole.viewer);
      expect(
        await call(
          'PATCH',
          '/automations/$rule/enabled',
          body: {'enabled': false},
        ),
        (404, 'AUTOMATION_NOT_FOUND'),
      );
    });

    test('revoked access hides the home and its devices', () async {
      final device = (await client.devices(homeId: second)).items.single.id;

      await hook('membership', {
        'email': email,
        'homeId': second,
        'role': null,
      });

      expect(await call('GET', '/devices/$device'), (404, 'DEVICE_NOT_FOUND'));
      expect((await client.devices(homeId: second)).items, isEmpty);
      final (_, homes) = await call('GET', '/homes');
      expect(homes, hasLength(1));
    });

    test('a new room needs a home when two are owned', () async {
      expect(await call('POST', '/rooms', body: {'name': 'N'}), (
        422,
        'HOME_REQUIRED',
      ));
      final room = await client.createRoom('N', homeId: second);
      expect(room.homeId, second);
      core.setMembership(email, second, null);
      expect(
        await call('POST', '/rooms', body: {'name': 'M', 'homeId': second}),
        (404, 'HOME_NOT_FOUND'),
      );
    });

    test('the instance role still applies', () async {
      core.setInstanceRole(email, UserRole.user);

      expect(await call('POST', '/rooms', body: {'name': 'N'}), (
        403,
        'HTTP_403',
      ));
    });
  });
}
