@Tags(['golden'])
library;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/rooms/application/room_actions.dart';
import 'package:gi_home/src/features/rooms/presentation/device_room_sheet.dart';
import 'package:gi_home/src/features/rooms/presentation/room_form_dialog.dart';
import 'package:gi_home/src/features/rooms/presentation/rooms_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_device_source.dart';
import '../support/golden.dart';
import '../support/home_access.dart';
import '../support/room_fixtures.dart';

/// Answers every create with "name taken", like GI Core does for "Salon".
class _TakenActions extends RoomActions {
  @override
  Future<RoomWriteResult> create(String name, {String? description}) async =>
      const RoomNameTaken();
}

/// Rooms (plan §4.3, v1.1): the list for the roles that edit and for USER,
/// no rooms, the create form with a taken name, and the device's room
/// picker.
void main() {
  final rooms = [
    for (final json in [
      {
        'id': '4b1e2f7a-8c3d-4e5f-9a6b-7c8d9e0f1a01',
        'name': 'Kotłownia',
        'description': 'Piec, zasobnik i pompa obiegowa',
        'sortOrder': 0,
        'createdAt': '2026-11-10T09:00:00.000Z',
        'updatedAt': '2026-11-10T09:00:00.000Z',
      },
      {
        'id': '4b1e2f7a-8c3d-4e5f-9a6b-7c8d9e0f1a02',
        'name': 'Salon',
        'description': null,
        'sortOrder': 1,
        'createdAt': '2026-11-10T09:00:00.000Z',
        'updatedAt': '2026-11-10T09:00:00.000Z',
      },
      {
        'id': '4b1e2f7a-8c3d-4e5f-9a6b-7c8d9e0f1a03',
        'name': 'Pomieszczenie gospodarcze na parterze obok garażu',
        'description': null,
        'sortOrder': 2,
        'createdAt': '2026-11-10T09:00:00.000Z',
        'updatedAt': '2026-11-10T09:00:00.000Z',
      },
    ])
      Room.fromJson(json),
  ];

  List<Override> overrides({
    UserRole role = UserRole.owner,
    List<Room>? list,
    bool taken = false,
  }) => [
    deviceReadSourceProvider.overrideWithValue(
      FakeDeviceSource(roomList: list ?? rooms),
    ),
    currentUserProvider.overrideWithValue(roomTestUser(role)),
    homesOverride(),
    clockProvider.overrideWithValue(() => goldenNow),
    if (taken) roomActionsProvider.overrideWith(_TakenActions.new),
  ];

  screenGoldens(
    'Rooms: list',
    fileName: 'rooms_list',
    screen: RoomsScreen.new,
    overrides: overrides,
  );

  screenGoldens(
    'Rooms: list for USER (read-only)',
    fileName: 'rooms_list_user',
    devices: const [GoldenDevice.smallPhone],
    screen: RoomsScreen.new,
    overrides: () => overrides(role: UserRole.user),
  );

  screenGoldens(
    'Rooms: none yet',
    fileName: 'rooms_empty',
    devices: const [GoldenDevice.smallPhone, GoldenDevice.largePhone],
    screen: RoomsScreen.new,
    overrides: () => overrides(list: const []),
  );

  screenGoldens(
    'Rooms: create form, name taken',
    fileName: 'rooms_form_name_taken',
    devices: const [GoldenDevice.smallPhone, GoldenDevice.largePhone],
    screen: () => const Scaffold(body: Center(child: RoomFormDialog())),
    overrides: () => overrides(taken: true),
    act: (tester) async {
      final fields = find.byKey(const ValueKey('room-name-field'));
      final saves = find.byKey(const ValueKey('room-form-save'));
      final count = fields.evaluate().length;
      for (var i = 0; i < count; i++) {
        await tester.enterText(fields.at(i), 'Salon');
        await tester.pump();
        await tester.tap(saves.at(i));
      }
      await tester.pumpAndSettle();
    },
  );

  screenGoldens(
    'Rooms: device room picker',
    fileName: 'device_room_picker',
    devices: const [GoldenDevice.smallPhone, GoldenDevice.largePhone],
    screen: () => Scaffold(
      body: DeviceRoomSheet(deviceId: 'd1', currentRoomId: rooms[1].id),
    ),
    overrides: overrides,
  );
}
