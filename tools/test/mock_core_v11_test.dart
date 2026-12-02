import 'dart:io';

import 'package:dio/dio.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_tools/mock_core.dart';
import 'package:test/test.dart';

/// mock_core rooms, device room assignment and automations (v1.1): state
/// lives in memory, bodies are whitelisted like Core's.
void main() {
  final root = findRepoRoot(from: Directory.current);
  final fixtures = MockCoreFixtures.load(
    resolveFixturesDir(fixturesRoot(root), readBackendRef(root)),
  );

  late MockCoreServer server;
  late GiCoreClient client;
  late Dio dio;

  setUp(() async {
    server = await MockCoreServer.start(
      core: MockCore(fixtures: fixtures),
      port: 0,
      log: (_) {},
    );
    client = GiCoreClient.create(
      address: ApplianceAddress.parse(server.baseUrl),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '0.0.0', platform: 'test'),
      decodeMode: DecodeMode.strict,
    );
    await client.login(email: 'dev@gihome.test', password: 'x');
    dio = Dio(
      BaseOptions(
        baseUrl: '${server.baseUrl}/api/v1',
        validateStatus: (_) => true,
        headers: {
          'authorization': 'Bearer ${await client.session.accessToken()}',
        },
      ),
    );
  });

  tearDown(() async {
    await client.close();
    await server.close();
  });

  String? code(Response<Object?> response) =>
      (response.data! as Map)['code'] as String?;

  group('rooms', () {
    test('create, list, duplicate, rename', () async {
      final before = await client.rooms();
      final created = await client.createRoom('  Garaż ', description: 'x');
      expect(created.name, 'Garaż');
      expect(await client.rooms(), hasLength(before.length + 1));

      final duplicate = await dio.post<Object?>(
        '/rooms',
        data: {'name': 'Garaż'},
      );
      expect(duplicate.statusCode, 409);
      expect(code(duplicate), 'ROOM_NAME_EXISTS');

      final renamed = await client.updateRoom(
        created.id,
        name: 'Warsztat',
        clearDescription: true,
      );
      expect(renamed.name, 'Warsztat');
      expect(renamed.description, isNull);

      final clash = await dio.patch<Object?>(
        '/rooms/${created.id}',
        data: {'name': before.first.name},
      );
      expect(code(clash), 'ROOM_NAME_EXISTS');
      final missing = await dio.patch<Object?>(
        '/rooms/00000000-0000-4000-8000-000000000000',
        data: {'name': 'Nowe'},
      );
      expect(missing.statusCode, 404);
      expect(code(missing), 'ROOM_NOT_FOUND');
    });

    test('rejects an empty name and unknown keys', () async {
      for (final body in [
        {'name': '   '},
        {'name': 'A', 'color': 'red'},
        {'description': 'no name'},
      ]) {
        final reply = await dio.post<Object?>('/rooms', data: body);
        expect(reply.statusCode, 400, reason: '$body');
        expect(code(reply), 'VALIDATION_FAILED');
      }
    });

    test('moves a device to a room and back to none', () async {
      final devices = await client.devices();
      final device = devices.items.first;
      final room = await client.createRoom('Piwnica');
      final moved = await client.setDeviceRoom(device.id, room.id);
      expect(moved.roomId, room.id);
      expect(
        (await client.devices()).items
            .firstWhere((d) => d.id == device.id)
            .roomId,
        room.id,
      );
      final cleared = await client.setDeviceRoom(device.id, null);
      expect(cleared.roomId, isNull);

      final unknown = await dio.patch<Object?>(
        '/devices/${device.id}',
        data: {'roomId': '00000000-0000-4000-8000-000000000000'},
      );
      expect(code(unknown), 'ROOM_NOT_FOUND');
      final extra = await dio.patch<Object?>(
        '/devices/${device.id}',
        data: {'roomId': room.id, 'name': 'x'},
      );
      expect(extra.statusCode, 400);
      expect(code(extra), 'VALIDATION_FAILED');
    });
  });

  group('automations', () {
    test('list, toggle without executions, delete, 404', () async {
      final rules = await client.automations();
      expect(rules, isNotEmpty);
      final rule = rules.first;

      final toggled = await client.setAutomationEnabled(
        rule.id,
        enabled: !rule.enabled,
      );
      expect(toggled.enabled, !rule.enabled);
      expect(toggled.executions, isEmpty);
      expect(toggled.lastError, isNull);

      await client.deleteAutomation(rule.id);
      expect(
        (await client.automations()).map((r) => r.id),
        isNot(contains(rule.id)),
      );
      final again = await dio.delete<Object?>('/automations/${rule.id}');
      expect(again.statusCode, 404);
      expect(code(again), 'AUTOMATION_NOT_FOUND');
      final patch = await dio.patch<Object?>(
        '/automations/${rule.id}/enabled',
        data: {'enabled': true},
      );
      expect(code(patch), 'AUTOMATION_NOT_FOUND');
    });

    test('the toggle body is strict', () async {
      final id = (await client.automations()).first.id;
      for (final body in [
        {'enabled': true, 'name': 'x'},
        {'enabled': 'yes'},
        <String, Object?>{},
      ]) {
        final reply = await dio.patch<Object?>(
          '/automations/$id/enabled',
          data: body,
        );
        expect(reply.statusCode, 400, reason: '$body');
        expect(code(reply), 'VALIDATION_FAILED');
      }
    });
  });
}
