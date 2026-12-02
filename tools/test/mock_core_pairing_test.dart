import 'dart:io';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_tools/mock_core.dart';
import 'package:test/test.dart';

/// Pairing and unpairing against `mock_core`, through the real client with
/// strict decoding.
void main() {
  final root = findRepoRoot(from: Directory.current);
  final fixtures = MockCoreFixtures.load(
    resolveFixturesDir(fixturesRoot(root), readBackendRef(root)),
  );

  late MockCore core;
  late MockCoreServer server;
  late GiCoreClient client;

  Future<void> start({MockCoreMode mode = MockCoreMode.current}) async {
    core = MockCore(fixtures: fixtures, mode: mode, pairingConfirmAfter: null);
    server = await MockCoreServer.start(core: core, port: 0);
    client = GiCoreClient.create(
      address: ApplianceAddress.parse(server.baseUrl),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '0.0.0', platform: 'test'),
      decodeMode: DecodeMode.strict,
    );
    await client.login(email: 'dev@gihome.test', password: 'x');
    await client.discoverHomes();
  }

  tearDown(() async {
    await client.close();
    await server.close();
  });

  Future<DevicePairing> claim(String code) => client.claimPairing(
    code: code,
    name: 'Kocioł',
    homeId: MockCore.defaultHomeId,
  );

  test('claim, confirm, open the new device, unpair', () async {
    await start();
    final claimed = await claim('4F7K-2PQ9');
    expect((await claim('4F7K-2PQ9')).pairingId, claimed.pairingId);
    expect(
      (await client.pairingStatus(claimed.pairingId)).state,
      PairingState.awaitingConfirm,
    );

    core.actOnPairings('confirm');
    final done = await client.pairingStatus(claimed.pairingId);

    expect(done.state, PairingState.completed);
    final id = done.deviceId!;
    expect((await client.devices()).items.map((d) => d.id), contains(id));
    final detail = await client.device(id);
    expect(detail.entities, isEmpty);
    expect(detail.communicationMode, CommunicationMode.giEdgeV1);

    expect((await client.unpairDevice(id)).unpaired, isTrue);
    expect(
      (await client.device(id)).communicationMode,
      CommunicationMode.legacyEsphome,
    );
  });

  test('a wrong code, a refusal and a cancel', () async {
    await start();
    await expectLater(claim('0000-0000'), throwsA(isA<NotFoundFailure>()));
    final refused = await claim('1111-1111');
    core.actOnPairings('refuse');
    expect(
      (await client.pairingStatus(refused.pairingId)).failureCode,
      'DEVICE_REFUSED',
    );
    final cancelled = await claim('2222-2222');
    expect(
      (await client.cancelPairing(cancelled.pairingId)).state,
      PairingState.cancelled,
    );
  });

  test('an older GI Core has no pairing', () async {
    await start(mode: MockCoreMode.legacy);
    await expectLater(
      client.pairingStatus('5a1f0000-0000-4000-8000-0000000000a1'),
      throwsA(isA<RouteAbsentFailure>()),
    );
  });
}
