import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/demo/data/demo_core.dart';

const boilerId = '9d3c6a52-1f0e-4c8b-a6d2-0b7e5f4a1c01';
const salonId = '4b1e2f7a-8c3d-4e5f-9a6b-7c8d9e0f1a02';
const pumpRule = 'cdemoautomation00000001';
const suspendedRule = 'cdemoautomation00000003';
const missingUuid = '00000000-0000-4000-8000-000000000000';

String demoFixtures() =>
    File('assets/demo_fixtures/demo_core.json').readAsStringSync();

void main() {
  late DemoCore core;

  DemoCore make({bool updateAvailable = false}) => DemoCore.fromJsonString(
    demoFixtures(),
    now: () => DateTime.utc(2026, 11, 20, 8),
    updateAvailable: updateAvailable,
  );

  setUp(() => core = make());

  DemoReply call(String method, String path, [Object? body]) =>
      core.handle(method, '/api/v1$path', body);

  void expectError(DemoReply reply, int status, String code) {
    expect(reply.status, status, reason: '${reply.body}');
    expect((reply.body! as Map)['code'], code);
  }

  /// The rooms of the home the demo user owns.
  List<Map<String, dynamic>> rooms() =>
      (core
                  .handle(
                    'GET',
                    '/api/v1/rooms',
                    null,
                    query: const {'homeId': DemoCore.demoHomeId},
                  )
                  .body!
              as List)
          .cast<Map<String, dynamic>>();

  group('rooms', () {
    test('create validates, trims and orders by sortOrder then name', () {
      final created = call('POST', '/rooms', {
        'name': '  Garaż ',
        'description': ' ',
        'sortOrder': 0,
      });
      expect(created.status, 201);
      final room = Room.fromJson(created.body! as Map<String, dynamic>);
      expect(room.name, 'Garaż');
      expect(room.description, isNull);
      expect(rooms().map((r) => r['name']), ['Garaż', 'Kotłownia', 'Salon']);

      call('POST', '/rooms', {'name': 'Antresola', 'sortOrder': 5});
      expect(rooms().last['name'], 'Antresola');
    });

    test('create rejects bad bodies and a duplicate name', () {
      for (final body in <Object?>[
        {'name': '   '},
        {'name': 'x' * 121},
        {'name': 'A', 'description': 'd' * 501},
        {'name': 'A', 'sortOrder': 10001},
        {'name': 'A', 'sortOrder': -1},
        {'name': 'A', 'color': 'red'},
        {'description': 'no name'},
        'text',
      ]) {
        expectError(call('POST', '/rooms', body), 400, 'VALIDATION_FAILED');
      }
      expectError(
        call('POST', '/rooms', {'name': 'Salon'}),
        409,
        'ROOM_NAME_EXISTS',
      );
      expect(rooms(), hasLength(2));
    });

    test('update renames, clears the description and reports errors', () {
      final renamed = call('PATCH', '/rooms/$salonId', {
        'name': 'Pokój dzienny',
        'description': 'Parter',
      });
      expect((renamed.body! as Map)['name'], 'Pokój dzienny');
      final cleared = call('PATCH', '/rooms/$salonId', {'description': null});
      expect((cleared.body! as Map)['description'], isNull);

      expectError(
        call('PATCH', '/rooms/$salonId', {'name': 'Kotłownia'}),
        409,
        'ROOM_NAME_EXISTS',
      );
      expectError(
        call('PATCH', '/rooms/$missingUuid', {'name': 'X'}),
        404,
        'ROOM_NOT_FOUND',
      );
      expectError(
        call('PATCH', '/rooms/not-a-uuid', {'name': 'X'}),
        400,
        'HTTP_400',
      );
      expectError(
        call('PATCH', '/rooms/$salonId', {'name': ''}),
        400,
        'VALIDATION_FAILED',
      );
      expectError(
        call('PATCH', '/rooms/$salonId', {'id': salonId}),
        400,
        'VALIDATION_FAILED',
      );
    });

    test('a device moves to a room and back; the body is whitelisted', () {
      DeviceListItem device() => DeviceListItem.fromJson(
        ((call('GET', '/devices').body! as Map)['items']! as List)
            .cast<Map<String, dynamic>>()
            .firstWhere((d) => d['id'] == boilerId),
      );
      final moved = call('PATCH', '/devices/$boilerId', {'roomId': salonId});
      expect((moved.body! as Map)['roomId'], salonId);
      expect(device().roomId, salonId);
      call('PATCH', '/devices/$boilerId', {'roomId': null});
      expect(device().roomId, isNull);

      expectError(
        call('PATCH', '/devices/$boilerId', {'roomId': missingUuid}),
        404,
        'ROOM_NOT_FOUND',
      );
      expectError(
        call('PATCH', '/devices/$boilerId', {'roomId': 'nope'}),
        400,
        'VALIDATION_FAILED',
      );
      for (final body in <Object?>[
        {'roomId': salonId, 'name': 'x'},
        {'name': 'x'},
        <String, Object?>{},
      ]) {
        expectError(
          call('PATCH', '/devices/$boilerId', body),
          400,
          'VALIDATION_FAILED',
        );
      }
      expect(device().roomId, isNull);
    });

    test('heatingSuspended keeps working', () {
      final reply = call('PATCH', '/devices/$boilerId', {
        'heatingSuspended': true,
      });
      expect((reply.body! as Map)['heatingSuspended'], isTrue);
    });
  });

  group('automations', () {
    List<Map<String, dynamic>> list() =>
        (call('GET', '/automations').body! as List)
            .cast<Map<String, dynamic>>();

    test('list decodes with the client models, unknown rule included', () {
      final rules = [for (final row in list()) Automation.fromJson(row)];
      expect(rules, hasLength(4));
      expect(rules.where((r) => r.enabled), hasLength(3));
      expect(rules.any((r) => r.lastError == 'HEATING_SUSPENDED'), isTrue);
    });

    test('toggle returns the updated row without executions', () {
      final reply = call('PATCH', '/automations/$suspendedRule/enabled', {
        'enabled': false,
      });
      final row = reply.body! as Map<String, dynamic>;
      expect(row['enabled'], isFalse);
      expect(row['lastError'], isNull);
      expect(row.containsKey('executions'), isFalse);
      final stored = list().firstWhere((r) => r['id'] == suspendedRule);
      expect(stored['enabled'], isFalse);
      expect(stored['lastError'], isNull);
    });

    test('toggle body is strict and the id must exist', () {
      for (final body in <Object?>[
        {'enabled': true, 'name': 'x'},
        {'enabled': 'yes'},
        <String, Object?>{},
        null,
      ]) {
        expectError(
          call('PATCH', '/automations/$pumpRule/enabled', body),
          400,
          'VALIDATION_FAILED',
        );
      }
      expectError(
        call('PATCH', '/automations/nope/enabled', {'enabled': true}),
        404,
        'AUTOMATION_NOT_FOUND',
      );
    });

    test('delete answers 200 {deleted: true} once', () {
      final reply = call('DELETE', '/automations/$pumpRule');
      expect(reply.status, 200);
      expect(reply.body, {'deleted': true});
      expect(list(), hasLength(3));
      expectError(
        call('DELETE', '/automations/$pumpRule'),
        404,
        'AUTOMATION_NOT_FOUND',
      );
    });

    test('a USER gets 403 on every owner/admin route', () {
      core.user['role'] = 'USER';
      expectError(call('GET', '/automations'), 403, 'HTTP_403');
      expectError(
        call('PATCH', '/automations/$pumpRule/enabled', {'enabled': true}),
        403,
        'HTTP_403',
      );
      expectError(call('DELETE', '/automations/$pumpRule'), 403, 'HTTP_403');
      expectError(call('POST', '/rooms', {'name': 'X'}), 403, 'HTTP_403');
      expectError(
        call('PATCH', '/devices/$boilerId', {'roomId': null}),
        403,
        'HTTP_403',
      );
      expectError(call('GET', '/appliance/updates/status'), 403, 'HTTP_403');
      expect(call('GET', '/rooms').status, 200);
    });
  });

  group('homes', () {
    List<Object?> listed(String path, String homeId) {
      final body = core
          .handle('GET', '/api/v1$path', null, query: {'homeId': homeId})
          .body;
      return body is List ? body : (body! as Map)['items']! as List;
    }

    test('the demo has an owned home and one that is view only', () {
      final reply = call('GET', '/homes');

      expect(reply.status, 200);
      expect(classifyHomeSupport(null), HomeSupport.supported);
      final homes = [
        for (final home in reply.body! as List)
          HomeSummary.fromJson(home as Map<String, dynamic>),
      ];
      expect(
        {for (final home in homes) home.id: home.role},
        {
          DemoCore.demoHomeId: HomeRole.owner,
          DemoCore.demoSecondHomeId: HomeRole.viewer,
          DemoCore.demoWorkshopHomeId: HomeRole.owner,
        },
      );
    });

    test('lists are narrowed to the home asked for', () {
      for (final path in const ['/devices', '/rooms']) {
        final mine = listed(path, DemoCore.demoHomeId);
        final other = listed(path, DemoCore.demoSecondHomeId);
        // The first home also has the GI Boiler, which has no room.
        expect(mine, hasLength(path == '/devices' ? 3 : 2), reason: path);
        expect(other, hasLength(1), reason: path);
        expect(
          (other.single! as Map)['homeId'],
          DemoCore.demoSecondHomeId,
          reason: path,
        );
      }
      expect(listed('/automations', DemoCore.demoSecondHomeId), isEmpty);
      expect(listed('/automations', DemoCore.demoHomeId), isNotEmpty);
      expectError(
        core.handle(
          'GET',
          '/api/v1/weather/current',
          null,
          query: const {'homeId': 'nope'},
        ),
        404,
        'HOME_NOT_FOUND',
      );
    });

    test('the view-only home refuses every write', () {
      const device = '9d3c6a52-1f0e-4c8b-a6d2-0b7e5f4a1c03';
      const room = '4b1e2f7a-8c3d-4e5f-9a6b-7c8d9e0f1a03';
      for (final (method, path, body) in <(String, String, Object?)>[
        (
          'PUT',
          '/devices/$device/entities/demo-porch-light/state',
          {'state': true},
        ),
        ('PATCH', '/devices/$device', {'heatingSuspended': true}),
        ('POST', '/devices/$device/schedules', <String, Object?>{}),
        ('PATCH', '/rooms/$room', {'name': 'X'}),
        ('POST', '/rooms', {'name': 'X', 'homeId': DemoCore.demoSecondHomeId}),
      ]) {
        expectError(call(method, path, body), 403, 'HOME_FORBIDDEN');
      }
      expect(call('GET', '/devices/$device').status, 200);
    });
  });

  group('updates', () {
    ApplianceUpdateStatus status(DemoCore core) =>
        ApplianceUpdateStatus.fromJson(
          core.handle('GET', '/api/v1/appliance/updates/status', null).body!
              as Map<String, dynamic>,
        );

    test('by default nothing is configured', () {
      final value = status(core);
      expect(value.configured, isFalse);
      expect(value.lastCheck, isNull);
    });

    test('the variant reports an available update', () {
      final value = status(make(updateAvailable: true));
      expect(value.configured, isTrue);
      expect(value.lastCheck!.updateAvailable, isTrue);
      expect(
        value.lastCheck!.services
            .where((s) => s.updateAvailable)
            .single
            .service,
        'gi-core',
      );
    });
  });
}
