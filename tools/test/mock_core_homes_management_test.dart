import 'dart:io';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_tools/mock_core.dart';
import 'package:test/test.dart';

/// Renaming a home and moving a device, through the real client with strict
/// decoding.
void main() {
  final root = findRepoRoot(from: Directory.current);
  final fixtures = MockCoreFixtures.load(
    resolveFixturesDir(fixturesRoot(root), readBackendRef(root)),
  );
  const email = 'dev@gihome.test';
  const first = MockCore.defaultHomeId;
  const second = MockCore.secondHomeId;

  late MockCore core;
  late MockCoreServer server;
  late GiCoreClient client;

  setUp(() async {
    core = MockCore(
      fixtures: fixtures,
      now: () => DateTime.utc(2026, 11, 19, 12),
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
    await client.discoverHomes();
  });

  tearDown(() async {
    await client.close();
    await server.close();
  });

  Matcher code(String value) =>
      throwsA(isA<ApiFailure>().having((f) => f.code, 'code', value));

  test('an owner renames a home', () async {
    await client.renameHome(first, ' Nowa nazwa ');

    final homes = await client.homes();
    expect(homes.singleWhere((h) => h.id == first).name, 'Nowa nazwa');
  });

  test('only an owner renames; strangers see no home', () async {
    core.setMembership(email, first, HomeRole.member);
    await expectLater(client.renameHome(first, 'x'), code('HOME_FORBIDDEN'));
    core.setMembership(email, first, null);
    await expectLater(client.renameHome(first, 'x'), code('HOME_NOT_FOUND'));
  });

  test('a moved device changes home and leaves its room', () async {
    final device = (await client.devices(homeId: first)).items.first;

    await client.moveDeviceToHome(device.id, second);

    final moved = (await client.devices(homeId: second)).items
        .singleWhere((d) => d.id == device.id);
    expect(moved.homeId, second);
    expect(moved.roomId, isNull);
    expect(
      (await client.devices(homeId: first)).items.map((d) => d.id),
      isNot(contains(device.id)),
    );
  });

  test('moving needs ownership of both homes', () async {
    final device = (await client.devices(homeId: first)).items.first;

    core.setMembership(email, second, HomeRole.member);
    await expectLater(
      client.moveDeviceToHome(device.id, second),
      code('HOME_FORBIDDEN'),
    );
    core.setMembership(email, second, null);
    await expectLater(
      client.moveDeviceToHome(device.id, second),
      code('HOME_NOT_FOUND'),
    );
    core
      ..setMembership(email, second, HomeRole.owner)
      ..setMembership(email, first, null);
    await expectLater(
      client.moveDeviceToHome(device.id, second),
      code('DEVICE_NOT_FOUND'),
    );
  });
}
