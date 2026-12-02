import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/core/widgets/message_banner.dart';
import 'package:gi_home/src/features/devices/application/rooms_notifier.dart';
import 'package:gi_home/src/features/homes/presentation/home_bound.dart';
import 'package:gi_home/src/features/rooms/application/room_actions.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the picker that moves device [deviceId] to another room, or to
/// none (OWNER and ADMIN; the device screen shows it to nobody else).
Future<void> showDeviceRoomSheet(
  BuildContext context, {
  required String deviceId,
  required String? currentRoomId,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => HomeBound(
    child: DeviceRoomSheet(deviceId: deviceId, currentRoomId: currentRoomId),
  ),
);

/// The rooms and "Nieprzypisane" to choose from. Picking one sends only the
/// `roomId`; the sheet closes once GI Core has confirmed it, and what the
/// screens then show is read back from GI Core. A room that no longer
/// exists reloads the list and the choice is offered again.
///
/// Moving a device between rooms does not change what it does, so unlike a
/// heating command it needs no confirmation of its own.
class DeviceRoomSheet extends ConsumerStatefulWidget {
  const new({required this.deviceId, required this.currentRoomId, super.key});

  final String deviceId;
  final String? currentRoomId;

  @override
  ConsumerState<DeviceRoomSheet> createState() => _DeviceRoomSheetState();
}

class _DeviceRoomSheetState extends ConsumerState<DeviceRoomSheet> {
  bool _busy = false;
  RoomWriteResult? _problem;

  Future<void> _pick(String? roomId) async {
    if (_busy) return;
    if (roomId == widget.currentRoomId) {
      Navigator.of(context).pop();
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _problem = null;
    });
    final result = await ref
        .read(roomActionsProvider.notifier)
        .moveDevice(widget.deviceId, roomId);
    if (!mounted) return;
    if (result is RoomWritten) {
      navigator.pop();
      messenger.showSnackBar(localizedSnackBar((l10n) => l10n.roomsMoved));
    } else {
      setState(() {
        _busy = false;
        _problem = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(roomActionsProvider);
    final l10n = context.l10n;
    final rooms = ref.watch(roomsProvider).data?.value ?? const <Room>[];
    final message = switch (_problem) {
      RoomGone() => l10n.roomsGone,
      RoomNameTaken() || RoomRejected() => l10n.roomsFormInvalid,
      RoomWriteFailed(:final error) => failureMessage(l10n, error),
      _ => null,
    };
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l10n.roomsPickerTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: LinearProgressIndicator(),
                ),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: MessageBanner(
                    key: const ValueKey('device-room-error'),
                    message: message,
                  ),
                ),
              _RoomOption(
                key: const ValueKey('room-option-none'),
                label: l10n.homeNoRoom,
                selected: widget.currentRoomId == null,
                onTap: _busy ? null : () => _pick(null),
              ),
              for (final room in rooms)
                _RoomOption(
                  key: ValueKey('room-option-${room.id}'),
                  label: room.name,
                  selected: widget.currentRoomId == room.id,
                  onTap: _busy ? null : () => _pick(room.id),
                ),
              if (rooms.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.roomsPickerNone),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomOption extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    selected: selected,
    trailing: selected ? const Icon(Icons.check) : null,
    onTap: onTap,
  );
}
