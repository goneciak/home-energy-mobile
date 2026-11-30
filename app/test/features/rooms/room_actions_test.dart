import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/devices/application/rooms_notifier.dart';
import 'package:gi_home/src/features/rooms/application/room_actions.dart';

import '../../support/room_fixtures.dart';

/// The room writes (plan §4.3, v1.1) against an in-process GI Core: who may
/// write, what is sent, how every answer is mapped, and that nothing is
/// ever retried.
void main() {
  late RoomsCore core;
  late GiCoreClient client;
  const unassignedDevice = '341584fe-d238-44e5-b97b-191ff594bb09';

  Future<ProviderContainer> start(UserRole role) async {
    core = RoomsCore();
    client = await core.client();
    addTearDown(client.close);
    final container = ProviderContainer(
      overrides: core.overrides(client, role),
    );
    addTearDown(container.dispose);
    container
      ..listen(roomActionsProvider, (_, _) {})
      ..listen(roomsProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    await container.read(roomsProvider.notifier).refresh();
    core.adapter.requests.clear();
    return container;
  }

  RoomActions actions(ProviderContainer c) =>
      c.read(roomActionsProvider.notifier);

  List<String> roomNames(ProviderContainer c) => [
    for (final room in c.read(roomsProvider).data!.value) room.name,
  ];

  group('who may write', () {
    for (final (role, allowed) in [
      (UserRole.owner, true),
      (UserRole.admin, true),
      (UserRole.user, false),
      (UserRole.service, false),
    ]) {
      test('$role: allowed is $allowed', () async {
        final container = await start(role);
        expect(container.read(roomsManageAllowedProvider), allowed);
      });
    }

    test('USER never causes a write request, whatever is asked', () async {
      final container = await start(UserRole.user);

      final results = [
        await actions(container).create('Garaż'),
        await actions(container)
            .update(core.rooms.first['id']! as String, name: 'Inna'),
        await actions(container).moveDevice(unassignedDevice, null),
      ];

      expect(results, everyElement(isA<RoomWriteFailed>()));
      expect(core.writes, isEmpty);
    });
  });

  group('create', () {
    test('sends the trimmed name only and reloads the rooms', () async {
      final container = await start(UserRole.owner);

      final result = await actions(container).create('  Garaż  ');

      expect(result, isA<RoomWritten>());
      expect((result as RoomWritten).room!.name, 'Garaż');
      // No description, no sortOrder: only what the user typed.
      expect(core.bodyOf('POST /api/v1/rooms'), {'name': 'Garaż'});
      expect(core.count('GET /api/v1/rooms'), 1);
      expect(roomNames(container), contains('Garaż'));
    });

    test('sends a description only when there is one', () async {
      final container = await start(UserRole.admin);

      await actions(container).create('Kuchnia', description: '  Parter ');

      expect(core.bodyOf('POST /api/v1/rooms'), {
        'name': 'Kuchnia',
        'description': 'Parter',
      });
      core.adapter.requests.clear();
      await actions(container).create('Łazienka', description: '   ');
      expect(core.bodyOf('POST /api/v1/rooms'), {'name': 'Łazienka'});
    });

    test('a name that is taken is told apart (409)', () async {
      final container = await start(UserRole.owner);
      final taken = core.rooms.first['name']! as String;

      final result = await actions(container).create(taken);

      expect(result, isA<RoomNameTaken>());
      expect(core.count('POST /api/v1/rooms'), 1);
      expect(roomNames(container), hasLength(core.rooms.length));
    });

    test('400 is a rejection, any other failure is kept as it is', () async {
      final container = await start(UserRole.owner);

      core.writeFailure = (400, 'VALIDATION_FAILED');
      expect(await actions(container).create('A'), isA<RoomRejected>());
      core.writeFailure = (400, 'ROOM_INVALID');
      expect(await actions(container).create('A'), isA<RoomRejected>());
      core.writeFailure = (403, 'HTTP_403');
      final forbidden = await actions(container).create('A');
      expect((forbidden as RoomWriteFailed).error, isA<ForbiddenFailure>());
    });

    test('is never retried, even when the server fails', () async {
      final container = await start(UserRole.owner);
      core.writeFailure = (500, 'HTTP_500');

      final result = await actions(container).create('Garaż');

      expect(result, isA<RoomWriteFailed>());
      expect(core.count('POST /api/v1/rooms'), 1);
      expect(roomNames(container), isNot(contains('Garaż')));
    });

    test('a second write while one runs is ignored', () async {
      final container = await start(UserRole.owner);
      core.hold = Completer<void>();

      final first = actions(container).create('Garaż');
      await Future<void>.delayed(Duration.zero);
      expect(container.read(roomActionsProvider), isTrue);
      final second = await actions(container).create('Pralnia');
      core.hold!.complete();

      expect(second, isA<RoomWriteFailed>());
      expect(await first, isA<RoomWritten>());
      expect(core.count('POST /api/v1/rooms'), 1);
      expect(container.read(roomActionsProvider), isFalse);
    });
  });

  group('rename', () {
    test('sends name and description, never the sort order', () async {
      final container = await start(UserRole.owner);
      final id = core.rooms.last['id']! as String;

      final result = await actions(container)
          .update(id, name: ' Gabinet ', description: 'Piętro');

      expect(result, isA<RoomWritten>());
      expect(core.bodyOf('PATCH /api/v1/rooms/$id'), {
        'name': 'Gabinet',
        'description': 'Piętro',
      });
      expect(roomNames(container), contains('Gabinet'));
    });

    test('an emptied description is cleared with null', () async {
      final container = await start(UserRole.owner);
      final id = core.rooms.first['id']! as String;

      await actions(container).update(id, name: 'Hol', description: '  ');

      expect(core.bodyOf('PATCH /api/v1/rooms/$id'), {
        'name': 'Hol',
        'description': null,
      });
    });

    test('409 is a taken name', () async {
      final container = await start(UserRole.owner);
      final id = core.rooms.first['id']! as String;
      final other = core.rooms.last['name']! as String;

      expect(
        await actions(container).update(id, name: other),
        isA<RoomNameTaken>(),
      );
    });

    test('404 ROOM_NOT_FOUND reloads the rooms and says it is gone', () async {
      final container = await start(UserRole.owner);
      final id = core.rooms.first['id']! as String;
      core.writeFailure = (404, 'ROOM_NOT_FOUND');
      core.rooms.removeAt(0);

      final result = await actions(container).update(id, name: 'Hol');

      expect(result, isA<RoomGone>());
      expect(core.count('GET /api/v1/rooms'), 1);
      expect(roomNames(container), hasLength(core.rooms.length));
    });
  });

  group('move a device', () {
    test('sends exactly {roomId} and uses what the server answers', () async {
      final container = await start(UserRole.owner);
      final roomId = core.rooms.first['id']! as String;

      final result = await actions(container)
          .moveDevice(unassignedDevice, roomId);

      expect(core.bodyOf('PATCH /api/v1/devices/$unassignedDevice'), {
        'roomId': roomId,
      });
      expect((result as RoomWritten).device!.roomId, roomId);
    });

    test('null unassigns, again with only the one key', () async {
      final container = await start(UserRole.admin);
      final assigned =
          core.devices.firstWhere((d) => d['roomId'] != null)['id']! as String;

      final result = await actions(container).moveDevice(assigned, null);

      expect(core.bodyOf('PATCH /api/v1/devices/$assigned'), {'roomId': null});
      expect((result as RoomWritten).device!.roomId, isNull);
    });

    test('a vanished room is reported and the rooms are reloaded', () async {
      final container = await start(UserRole.owner);
      core.writeFailure = (404, 'ROOM_NOT_FOUND');

      final result = await actions(container)
          .moveDevice(unassignedDevice, core.rooms.first['id']! as String);

      expect(result, isA<RoomGone>());
      expect(core.count('GET /api/v1/rooms'), 1);
    });

    test('a failure changes nothing and is not retried', () async {
      final container = await start(UserRole.owner);
      core.writeFailure = (500, 'HTTP_500');

      final result = await actions(container)
          .moveDevice(unassignedDevice, core.rooms.first['id']! as String);

      expect(result, isA<RoomWriteFailed>());
      expect(core.count('PATCH /api/v1/devices/$unassignedDevice'), 1);
      expect(
        core.devices.firstWhere((d) => d['id'] == unassignedDevice)['roomId'],
        isNull,
      );
    });
  });
}
