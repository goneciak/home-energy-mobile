import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_detail_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_list_notifier.dart';
import 'package:gi_home/src/features/devices/application/rooms_notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'room_actions.g.dart';

/// Whether the signed-in role may create and rename rooms and move devices
/// between them (OWNER and ADMIN). Nothing here calls GI Core without it,
/// so USER never causes a 403, and USER sees no edit control.
@Riverpod(keepAlive: true)
bool roomsManageAllowed(Ref ref) {
  final role = ref.watch(currentUserProvider.select((user) => user?.role));
  return role != null &&
      GiEndpoints.roomsCreate.allows(role) &&
      GiEndpoints.roomsUpdate.allows(role) &&
      GiEndpoints.updateDevice.allows(role);
}

/// How a room write ended.
sealed class RoomWriteResult {
  const new();
}

/// The server confirmed the change: [room] for create and rename, [device]
/// (with the `roomId` GI Core now has) for a move.
final class RoomWritten extends RoomWriteResult {
  const new({this.room, this.device});

  final Room? room;
  final DeviceListItem? device;
}

/// `409 ROOM_NAME_EXISTS`.
final class RoomNameTaken extends RoomWriteResult {
  const new();
}

/// `404 ROOM_NOT_FOUND`: the room is gone (deleted in the web panel, say);
/// the rooms are reloaded.
final class RoomGone extends RoomWriteResult {
  const new();
}

/// `400` (`VALIDATION_FAILED`, `ROOM_INVALID`): GI Core did not accept the
/// values.
final class RoomRejected extends RoomWriteResult {
  const new();
}

/// Any other failure, or a write that was not allowed or was already
/// running; nothing changed.
final class RoomWriteFailed extends RoomWriteResult {
  const new(this.error);

  final Object error;
}

/// The room writes (plan §4.3, v1.1): create, rename and moving a device to
/// a room. The state is whether a write is in flight; a second one is
/// ignored meanwhile. The form and the picker watch it while they are open,
/// which keeps it alive across the request.
///
/// Never optimistic, retried or queued: what the screens show is read back
/// from GI Core after a 2xx (the rooms, the device list and, when open, the
/// device). None of these writes touches heating, so they need no
/// confirmation step beyond the form itself.
@riverpod
class RoomActions extends _$RoomActions {
  @override
  bool build() => false;

  /// `POST /rooms`. The caller has validated the name (see `RoomForm`); an
  /// empty [description] is not sent. `sortOrder` is never sent.
  Future<RoomWriteResult> create(String name, {String? description}) =>
      _run((client) async {
        final room = await client.createRoom(
          name.trim(),
          description: _nonEmpty(description),
        );
        await _reloadRooms();
        return RoomWritten(room: room);
      });

  /// `PATCH /rooms/:id` with the name and the description (an empty one
  /// clears it); the `sortOrder` the room has stays as it is.
  Future<RoomWriteResult> update(
    String id, {
    required String name,
    String? description,
  }) => _run((client) async {
    final text = _nonEmpty(description);
    final room = await client.updateRoom(
      id,
      name: name.trim(),
      description: text,
      clearDescription: text == null,
    );
    await _reloadRooms();
    return RoomWritten(room: room);
  });

  /// `PATCH /devices/:id` with only `{"roomId": …}`; a `null` [roomId]
  /// unassigns the device.
  Future<RoomWriteResult> moveDevice(String deviceId, String? roomId) =>
      _run((client) async {
        final device = await client.setDeviceRoom(deviceId, roomId);
        await _reloadDevices(deviceId);
        return RoomWritten(device: device);
      });

  /// Reads back what the screens show after a 2xx. Best effort: the write
  /// is already confirmed, so a reload that fails must not turn it into a
  /// failed one; the next poll catches up.
  Future<void> _reloadRooms() async {
    try {
      await ref.read(roomsProvider.notifier).refresh();
    } on Object {
      // Kept in the rooms state by the notifier itself.
    }
  }

  Future<void> _reloadDevices(String deviceId) async {
    try {
      if (ref.read(deviceListProvider.exists)) {
        await ref.read(deviceListProvider.notifier).refresh();
      }
      if (ref.read(deviceDetailProvider(deviceId).exists)) {
        await ref.read(deviceDetailProvider(deviceId).notifier).refresh();
      }
    } on Object {
      // See above.
    }
  }

  static String? _nonEmpty(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Future<RoomWriteResult> _run(
    Future<RoomWriteResult> Function(GiCoreClient client) write,
  ) async {
    final client = ref.read(giCoreClientProvider);
    if (state || client == null || !ref.read(roomsManageAllowedProvider)) {
      return RoomWriteFailed(StateError('room write not allowed'));
    }
    state = true;
    try {
      return await write(client);
    } on ApiFailure catch (failure) {
      if (failure.code == GiErrorCodes.roomNameExists) {
        return const RoomNameTaken();
      }
      if (failure.code == GiErrorCodes.roomNotFound) {
        await _reloadRooms();
        return const RoomGone();
      }
      if (failure is ValidationFailure ||
          failure.code == GiErrorCodes.roomInvalid) {
        return const RoomRejected();
      }
      return RoomWriteFailed(failure);
    } on Object catch (error) {
      return RoomWriteFailed(error);
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
