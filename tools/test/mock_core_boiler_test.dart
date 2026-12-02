import 'dart:io';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_tools/mock_core.dart';
import 'package:test/test.dart';

/// The synthetic GI Boiler of `mock_core --shadow-boiler`, read through the
/// real client with strict decoding.
void main() {
  final root = findRepoRoot(from: Directory.current);
  final fixtures = MockCoreFixtures.load(
    resolveFixturesDir(fixturesRoot(root), readBackendRef(root)),
  );
  const boilerId = 'b0b0b0b0-0000-4000-8000-0000000000b1';

  late MockCoreServer server;
  late GiCoreClient client;

  Future<void> start({bool boiler = true, MockCoreMode? mode}) async {
    final core = MockCore(
      fixtures: fixtures,
      now: () => DateTime.utc(2026, 11, 19, 12),
      shadowBoiler: boiler,
      mode: mode ?? MockCoreMode.current,
    );
    server = await MockCoreServer.start(core: core, port: 0, log: (_) {});
    client = GiCoreClient.create(
      address: ApplianceAddress.parse(server.baseUrl),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '0.0.0', platform: 'test'),
      decodeMode: DecodeMode.strict,
    );
    await client.login(email: 'dev@gihome.test', password: 'x');
  }

  tearDown(() async {
    await client.close();
    await server.close();
  });

  test('lists a SHADOW boiler with its entities and configuration', () async {
    await start();

    final list = await client.devices();
    final detail = await client.device(boilerId);
    final config = await client.boilerConfig(boilerId);

    expect(list.items.map((d) => d.id), contains(boilerId));
    expect(detail.entities.map((e) => e.sourceName), contains('device.mode'));
    expect(detail.lastSeenAt, DateTime.utc(2026, 11, 19, 12));
    expect(config.supported, isTrue);
    expect(config.mode, 'SHADOW');
    expect(config.field('roomSetpoint')?.applied, 22.0);
    expect(config.diagnostics['armed'], false);
  });

  test('another device publishes no configuration', () async {
    await start();
    final other = (await client.devices()).items.first.id;

    final config = await client.boilerConfig(other);

    expect(config.deviceId, other);
    expect(config.supported, isFalse);
    expect(config.fields, isEmpty);
  });

  test('an unknown device is DEVICE_NOT_FOUND', () async {
    await start();

    await expectLater(
      client.boilerConfig('00000000-0000-4000-8000-000000000999'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('without the flag there is no boiler', () async {
    await start(boiler: false);

    expect(
      (await client.devices()).items.map((d) => d.id),
      isNot(contains(boilerId)),
    );
    await expectLater(
      client.boilerConfig(boilerId),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('a legacy GI Core has no such route', () async {
    await start(mode: MockCoreMode.legacy);

    await expectLater(
      client.boilerConfig(boilerId),
      throwsA(isA<RouteAbsentFailure>()),
    );
  });
}
