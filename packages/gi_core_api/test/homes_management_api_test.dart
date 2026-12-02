import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';

const _homeId = '0a93048f-1c17-495f-9d0e-19b200f5651a';
const _otherHome = 'd2000000-0000-4000-8000-000000000002';
const _deviceId = '00000000-0000-4000-8000-0000000000b1';

/// Renaming a home and moving a device to another one.
void main() {
  late FakeCore core;
  late GiCoreClient client;

  setUp(() async {
    core = FakeCore();
    client = testClient(core, decodeMode: DecodeMode.strict);
    core
      ..on(
        'POST',
        '/auth/login',
        (_) => FakeResponse.json(
          loginBody(),
          headers: {
            'set-cookie': [setCookieFor(testCookieValue1)],
          },
        ),
      )
      ..on('GET', '/homes', (_) => FakeResponse.json(<Object>[]));
    await client.login(email: 'a@b.c', password: 'pw');
  });

  tearDown(() => client.close());

  test('both are catalogued writes for any instance role', () {
    for (final endpoint in [
      GiEndpoints.homeRename,
      GiEndpoints.deviceHomeAssign,
    ]) {
      expect(endpoint.addedIn, homesBackendRef, reason: endpoint.id);
      expect(endpoint.isIdempotent, isFalse);
      expect(endpoint.maxRetries, 0);
      for (final role in UserRole.values.where((r) => r != UserRole.unknown)) {
        expect(endpoint.allows(role), isTrue, reason: endpoint.id);
      }
    }
    expect(GiEndpoints.homeRename.method, HttpMethod.patch);
    expect(GiEndpoints.deviceHomeAssign.method, HttpMethod.put);
    expect(GiEndpoints.deviceHomeAssign.homeScope, HomeScope.body);
  });

  group('rename', () {
    const path = '/homes/$_homeId';

    test('sends the trimmed name and ignores whatever is answered', () async {
      core.on('PATCH', path, (_) => FakeResponse.json({'anything': 1}));

      await client.renameHome(_homeId, '  Nowa nazwa ');

      expect(core.requestsTo('PATCH', path).single.json, {
        'name': 'Nowa nazwa',
      });
    });

    test('a name outside 1-80 characters is never sent', () async {
      for (final name in ['', '   ', 'a' * 81]) {
        expect(isValidHomeName(name), isFalse);
        expect(() => client.renameHome(_homeId, name), throwsArgumentError);
      }
      expect(isValidHomeName(' ${'a' * 80} '), isTrue);
      expect(core.requestsTo('PATCH', path), isEmpty);
    });

    test('a refusal keeps its code and is sent once', () async {
      core.on(
        'PATCH',
        path,
        (_) => FakeResponse.json(
          fixtureJson(
            'HomesController_rename/home_forbidden_handwritten.json',
            ref: homesBackendRef,
          ),
          status: 403,
        ),
      );

      await expectLater(
        client.renameHome(_homeId, 'x'),
        throwsA(
          isA<ForbiddenFailure>().having(
            (f) => f.code,
            'code',
            'HOME_FORBIDDEN',
          ),
        ),
      );
      expect(core.requestsTo('PATCH', path), hasLength(1));
    });
  });

  test('a GI Core without the routes answers HTTP_404', () async {
    core.on(
      'PATCH',
      '/homes/$_homeId',
      (_) => FakeResponse.json(
        fixtureJson(
          'HomesController_rename/error_route_absent_handwritten.json',
          ref: '8be59cd',
        ),
        status: 404,
      ),
    );
    await expectLater(
      client.renameHome(_homeId, 'x'),
      throwsA(isA<RouteAbsentFailure>()),
    );
  });

  group('move a device', () {
    const path = '/homes/devices/$_deviceId/home';

    test('sends the target home and accepts 204', () async {
      await client.discoverHomes();
      core.on('PUT', path, (_) => FakeResponse.empty());

      await client.moveDeviceToHome(_deviceId, _otherHome);

      expect(core.requestsTo('PUT', path).single.json, {'homeId': _otherHome});
    });

    test('is never sent to a GI Core not proven to have homes', () {
      expect(
        () => client.moveDeviceToHome(_deviceId, _otherHome),
        throwsArgumentError,
      );
      expect(core.requestsTo('PUT', path), isEmpty);
    });

    test('an unknown route is reported as absent', () async {
      await client.discoverHomes();
      core.on(
        'PUT',
        path,
        (_) => FakeResponse.json(
          fixtureJson(
            'HomesController_moveDevice/error_route_absent_handwritten.json',
            ref: '8be59cd',
          ),
          status: 404,
        ),
      );

      await expectLater(
        client.moveDeviceToHome(_deviceId, _otherHome),
        throwsA(isA<RouteAbsentFailure>()),
      );
    });

    test('a refusal keeps its code', () async {
      await client.discoverHomes();
      core.on(
        'PUT',
        path,
        (_) => FakeResponse.json(
          fixtureJson(
            'HomesController_moveDevice/home_forbidden_handwritten.json',
            ref: homesBackendRef,
          ),
          status: 403,
        ),
      );

      await expectLater(
        client.moveDeviceToHome(_deviceId, _otherHome),
        throwsA(isA<ForbiddenFailure>()),
      );
    });
  });
}
