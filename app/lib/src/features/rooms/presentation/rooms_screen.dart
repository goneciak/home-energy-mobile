import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/state_views.dart';
import 'package:gi_home/src/features/devices/application/rooms_notifier.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/rooms/application/room_actions.dart';
import 'package:gi_home/src/features/rooms/presentation/room_form_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// "Pomieszczenia" under Settings (plan §4.3, v1.1): the rooms of the home
/// with their descriptions. OWNER and ADMIN can add one and edit each; every
/// other role sees the list and nothing to change. Rooms are never deleted
/// here. Pull down to reload.
class RoomsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = GiTokens.of(context);
    final rooms = ref.watch(roomsProvider);
    final manage = ref.watch(roomsManageAllowedProvider);
    final data = rooms.data?.value;
    Future<void> reload() {
      unawaited(ref.read(homeContextProvider.notifier).refresh());
      return ref.read(roomsProvider.notifier).refresh();
    }

    final Widget body;
    if (data != null) {
      body = RefreshIndicator(
        onRefresh: reload,
        child: data.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  EmptyState(
                    icon: Icons.meeting_room_outlined,
                    title: manage
                        ? l10n.roomsEmptyTitle
                        : l10n.roomsEmptyReadOnly,
                    body: manage ? l10n.roomsEmptyBody : null,
                  ),
                ],
              )
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.only(
                  top: tokens.gap / 2,
                  // Room for the add button over the last row.
                  bottom: manage ? 96 : tokens.gap,
                ),
                children: [for (final room in data) _RoomTile(room: room)],
              ),
      );
    } else if (rooms.error != null) {
      body = Center(
        child: EmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.roomsLoadError,
          action: FilledButton.icon(
            onPressed: reload,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.actionRetry),
          ),
        ),
      );
    } else {
      body = const LoadingView();
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.roomsTitle)),
      body: body,
      floatingActionButton: manage && data != null
          ? FloatingActionButton.extended(
              key: const ValueKey('rooms-add'),
              onPressed: () => showRoomFormDialog(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.roomsAdd),
            )
          : null,
    );
  }
}

class _RoomTile extends ConsumerWidget {
  const new({required this.room});

  final Room room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final manage = ref.watch(roomEditAllowedProvider(room.homeId));
    final description = room.description;
    final hasDescription = description != null && description.trim().isNotEmpty;
    return ListTile(
      key: ValueKey('room-${room.id}'),
      leading: const Icon(Icons.meeting_room_outlined),
      title: Text(room.name),
      subtitle: Text(hasDescription ? description : l10n.roomsNoDescription),
      trailing: manage
          ? IconButton(
              key: ValueKey('room-edit-${room.id}'),
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.roomsEdit(room.name),
              onPressed: () => showRoomFormDialog(context, room: room),
            )
          : null,
    );
  }
}
