import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/features/demo/data/demo_core.dart';
import 'package:gi_home/src/features/demo/data/demo_pairing.dart';

import '../demo/demo_core_test.dart' show demoFixtures;

void main() {
  late DateTime now;
  late DemoCore core;

  setUp(() {
    now = DateTime.utc(2026, 12, 2, 10);
    core = DemoCore.fromJsonString(demoFixtures(), now: () => now);
  });

  DemoReply claim(String code, {String home = DemoCore.demoHomeId}) =>
      core.handle('POST', '/api/v1/device-pairing', {
        'code': code,
        'name': 'Nowy kocioł',
        'homeId': home,
      });

  Map<String, Object?> body(DemoReply reply) =>
      reply.body! as Map<String, Object?>;

  test('the demo confirms by itself, adds the device and unpairs it', () {
    final claimed = body(claim('4F7K-2PQ9'));
    final path = '/api/v1/device-pairing/${claimed['pairingId']}';
    expect(claimed['state'], 'AWAITING_CONFIRM');

    now = now.add(DemoPairings.completeAfter);
    final done = body(core.handle('GET', path, null));

    expect(done['state'], 'COMPLETED');
    final id = done['deviceId']! as String;
    expect(core.deviceDetail(id)?['entities'], isEmpty);
    // A new device has not reported, however long one waits.
    now = now.add(const Duration(minutes: 5));
    expect(core.deviceDetail(id)?['lastSeenAt'], isNull);

    final unpaired = core.handle(
      'POST',
      '/api/v1/device-pairing/devices/$id/unpair',
      null,
    );
    expect(unpaired.status, 200);
    now = now.add(const Duration(minutes: 5));
    expect(core.deviceDetail(id)?['communicationMode'], 'LEGACY_ESPHOME');
  });

  test('a wrong code and a home one may only look at are refused', () {
    expect(claim(DemoPairings.wrongCode).status, 404);
    expect(claim('4F7K-2PQ9', home: DemoCore.demoSecondHomeId).status, 403);
  });
}
