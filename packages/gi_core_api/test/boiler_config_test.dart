import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/fake_core.dart';

const _deviceId = '00000000-0000-4000-8000-0000000000b1';
const _path = '/devices/$_deviceId/boiler/config';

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

  test('the endpoint is a retried read for any role, newer than the pin', () {
    const endpoint = GiEndpoints.boilerConfig;

    expect(endpoint.method, HttpMethod.get);
    expect(endpoint.path, '/devices/{id}/boiler/config');
    expect(endpoint.isIdempotent, isTrue);
    expect(endpoint.addedIn, homesBackendRef);
    for (final role in UserRole.values.where((r) => r != UserRole.unknown)) {
      expect(endpoint.allows(role), isTrue, reason: '$role');
    }
  });

  test('decodes the SHADOW configuration under strict decoding', () async {
    core.on(
      'GET',
      _path,
      (_) => FakeResponse.json(
        fixtureJson(
          'BoilerConfigController_get/shadow_handwritten.json',
          ref: homesBackendRef,
        ),
      ),
    );

    final config = await client.boilerConfig(_deviceId);

    expect(config.supported, isTrue);
    expect(config.mode, 'SHADOW');
    expect(config.revision, 12);
    expect(config.deviceOnline, isTrue);
    expect(config.syncedAt, DateTime.utc(2026));
    expect(config.field('roomSetpoint')?.applied, 21.5);
    // Core answers what this caller could write; the app ignores it.
    expect(config.field('roomSetpoint')?.writable, isTrue);
    expect(config.field('unknown'), isNull);
    expect(config.diagnostics['armed'], 0);
    expect(config.notRemote.service, contains('coPumpOn'));
    expect(config.notRemote.localOnly, contains('mode(ACTIVE)'));
    expect(config.field('pumpMode')?.options, hasLength(4));
    expect(config.weather?.forecastOutdoorC, 3.5);
    expect(config.weather?.hypotheticalSupplyTargetC, 38);
    expect(config.weather?.decisionReason, 'heating-curve');
    expect(config.strategy?.available, hasLength(2));
  });

  test('a device without a configuration decodes to nulls, not zeros', () {
    final config = BoilerConfig.fromJson(
      fixtureObject(
        'BoilerConfigController_get/unsupported_handwritten.json',
        ref: homesBackendRef,
      ),
    );

    expect(config.supported, isFalse);
    expect(config.revision, isNull);
    expect(config.syncedAt, isNull);
    expect(config.deviceOnline, isFalse);
    expect(config.fields, isNotEmpty);
    expect(config.fields.map((f) => f.applied), everyElement(isNull));
    expect(config.notRemote.service, isNotEmpty);
    expect(config.diagnostics, isEmpty);
    expect(config.weather?.forecastOutdoorC, isNull);
  });

  test('an unexpected notRemote never costs the configuration', () {
    for (final odd in <Object?>[
      null,
      <Object?>[],
      'x',
      <String, Object?>{},
      {'SERVICE': 'x', 'LOCAL_ONLY': null},
    ]) {
      final config = BoilerConfig.fromJson({
        'deviceId': _deviceId,
        'revision': 3,
        'notRemote': odd,
      });

      expect(config.revision, 3, reason: '$odd');
      expect(config.notRemote.service, isEmpty, reason: '$odd');
      expect(config.notRemote.localOnly, isEmpty, reason: '$odd');
    }
    final mixed = BoilerConfig.fromJson({
      'deviceId': _deviceId,
      'notRemote': {
        'SERVICE': ['a', 1, null],
        'OTHER': ['b'],
      },
    });
    expect(mixed.notRemote.service, ['a']);
  });

  test('a route this GI Core lacks is RouteAbsentFailure', () async {
    core.on(
      'GET',
      _path,
      (_) => FakeResponse.json(
        fixtureJson(
          'BoilerConfigController_get/error_route_absent_handwritten.json',
        ),
        status: 404,
      ),
    );

    await expectLater(
      client.boilerConfig(_deviceId),
      throwsA(isA<RouteAbsentFailure>()),
    );
  });
}
