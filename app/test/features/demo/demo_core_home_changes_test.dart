import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/features/demo/data/demo_core.dart';

const _boiler = '9d3c6a52-1f0e-4c8b-a6d2-0b7e5f4a1c04';
const String _first = DemoCore.demoHomeId;
const String _second = DemoCore.demoSecondHomeId;
const String _workshop = DemoCore.demoWorkshopHomeId;

/// Renaming and moving in the demo.
void main() {
  late DemoCore core;

  setUp(() {
    core = DemoCore.fromJsonString(
      File('assets/demo_fixtures/demo_core.json').readAsStringSync(),
      now: () => DateTime.utc(2026, 11, 20, 8),
    );
  });

  DemoReply call(String method, String path, [Object? body]) =>
      core.handle(method, '/api/v1$path', body);

  Object? codeOf(DemoReply reply) =>
      (reply.body! as Map<String, dynamic>)['code'];

  List<Map<String, dynamic>> homes() =>
      (call('GET', '/homes').body! as List).cast<Map<String, dynamic>>();

  test('the owner renames a home, a viewer may not', () {
    expect(call('PATCH', '/homes/$_first', {'name': ' Nowy '}).status, 200);
    expect(homes().singleWhere((h) => h['id'] == _first)['name'], 'Nowy');
    expect(
      codeOf(call('PATCH', '/homes/$_second', {'name': 'x'})),
      'HOME_FORBIDDEN',
    );
    expect(
      codeOf(call('PATCH', '/homes/nothing', {'name': 'x'})),
      'HOME_NOT_FOUND',
    );
    expect(call('PATCH', '/homes/$_first', {'name': ''}).status, 400);
  });

  test('a device moves between owned homes and leaves its room', () {
    final reply = call('PUT', '/homes/devices/$_boiler/home', {
      'homeId': _workshop,
    });

    expect(reply.status, 204);
    final device = core.deviceDetail(_boiler)!;
    expect(device['homeId'], _workshop);
    expect(device['roomId'], isNull);
  });

  test('the owner adds rooms to the second owned home', () {
    Map<String, Object?> room(String home) => {'homeId': home, 'name': 'Hala'};

    final created = call('POST', '/rooms', room(_workshop));

    expect(created.status, 201);
    final row = created.body! as Map<String, dynamic>;
    expect(row['homeId'], _workshop);
    final listed =
        core
                .handle(
                  'GET',
                  '/api/v1/rooms',
                  null,
                  query: {'homeId': _workshop},
                )
                .body!
            as List;
    expect(listed.cast<Map<String, dynamic>>().single['id'], row['id']);
    // Names are unique within one home only.
    expect(codeOf(call('POST', '/rooms', room(_workshop))), 'ROOM_NAME_EXISTS');
    final elsewhere = call('POST', '/rooms', room(_first));
    expect(elsewhere.status, 201);
    final other =
        call('POST', '/rooms', {'homeId': _workshop, 'name': 'Strych'}).body!
            as Map<String, dynamic>;
    expect(
      codeOf(call('PATCH', '/rooms/${other['id']}', {'name': 'Hala'})),
      'ROOM_NAME_EXISTS',
    );
    expect(codeOf(call('POST', '/rooms', room(_second))), 'HOME_FORBIDDEN');
    expect(codeOf(call('POST', '/rooms', room('nothing'))), 'HOME_NOT_FOUND');
  });

  test('moving needs ownership of the target, and a known device', () {
    expect(
      codeOf(call('PUT', '/homes/devices/$_boiler/home', {'homeId': _second})),
      'HOME_FORBIDDEN',
    );
    expect(
      codeOf(call('PUT', '/homes/devices/nothing/home', {'homeId': _workshop})),
      'DEVICE_NOT_FOUND',
    );
    expect(
      call('PUT', '/homes/devices/$_boiler/home', <String, Object?>{}).status,
      400,
    );
  });
}
