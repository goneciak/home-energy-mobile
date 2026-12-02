import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/core/widgets/section_header.dart';
import 'package:gi_home/src/core/widgets/skeleton.dart';
import 'package:gi_home/src/core/widgets/state_views.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/application/home_management_providers.dart';
import 'package:gi_home/src/features/homes/application/permission_providers.dart';
import 'package:gi_home/src/features/homes/domain/permission_resolver.dart';
import 'package:material_ui/material_ui.dart';

/// Why a rename or a move did not happen, or may not have.
String homeChangeFailureMessage(AppLocalizations l10n, ApiFailure failure) {
  if (leavesOutcomeUnknown(failure)) return l10n.homesChangeUnknown;
  return switch (failure.code) {
    GiErrorCodes.deviceNotFound => l10n.homesDeviceGone,
    GiErrorCodes.homeNotFound => l10n.homesHomeGone,
    _ => failureMessage(l10n, failure),
  };
}

/// Asks for the new name of a home called [current]. Completes with the name
/// without surrounding spaces, or `null` when cancelled.
Future<String?> showRenameHome(BuildContext context, String current) =>
    showDialog<String>(
      context: context,
      builder: (context) => _RenameDialog(current),
    );

class _RenameDialog extends StatefulWidget {
  const new(this.current);

  final String current;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ValueListenableBuilder(
      valueListenable: _name,
      builder: (context, value, _) {
        final valid = isValidHomeName(value.text);
        void save() => Navigator.of(context).pop(value.text.trim());
        return AlertDialog(
          scrollable: true,
          title: Text(l10n.homesRenameTitle),
          content: TextField(
            key: const ValueKey('rename-name'),
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.homesRenameLabel,
              errorText: valid ? null : l10n.homesRenameInvalid,
              errorMaxLines: 4,
            ),
            onSubmitted: valid ? (_) => save() : null,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              key: const ValueKey('rename-confirm'),
              onPressed: valid ? save : null,
              child: Text(l10n.homesRenameConfirm),
            ),
          ],
        );
      },
    );
  }
}

/// The devices of the active [home] and moving one of them to another home,
/// offered to who owns both (GI Core checks it again).
class HomeDevicesSection extends ConsumerStatefulWidget {
  const new({required this.home, required this.homes, super.key});

  final HomeSummary home;

  /// All homes of the user.
  final List<HomeSummary> homes;

  @override
  ConsumerState<HomeDevicesSection> createState() => _HomeDevicesSectionState();
}

class _HomeDevicesSectionState extends ConsumerState<HomeDevicesSection> {
  bool _busy = false;

  bool _mayMove(String homeId) => ref
      .read(accessContextProvider)
      .allows(HomeOperation.transferDevice, homeId: homeId);

  Future<void> _move(DeviceListItem device, List<HomeSummary> targets) async {
    final messenger = ScaffoldMessenger.of(context);
    final management = ref.read(homeManagementProvider);
    final from = widget.home;
    final target = await showDialog<HomeSummary>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.l10n.homesMovePick(device.name)),
        children: [
          for (final home in targets)
            SimpleDialogOption(
              key: ValueKey('move-target-${home.id}'),
              onPressed: () => Navigator.of(context).pop(home),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Text(home.name),
            ),
        ],
      ),
    );
    if (target == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        return AlertDialog(
          scrollable: true,
          title: Text(l10n.homesMoveTitle(device.name)),
          content: Text(l10n.homesMoveBody(from.name, target.name)),
          actions: [
            TextButton(
              key: const ValueKey('confirm-cancel'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              key: const ValueKey('confirm-ok'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.homesMoveConfirm),
            ),
          ],
        );
      },
    );
    // The roles may have changed while the dialogs were open.
    if (!(confirmed ?? false) ||
        !mounted ||
        !_mayMove(from.id) ||
        !_mayMove(target.id)) {
      return;
    }
    setState(() => _busy = true);
    final failure = await management.moveDevice(device.id, target.id);
    if (mounted) setState(() => _busy = false);
    messenger.showSnackBar(
      localizedSnackBar(
        (l10n) => failure == null
            ? l10n.homesMoved(device.name, target.name)
            : homeChangeFailureMessage(l10n, failure),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final home = widget.home;
    final access = ref.watch(accessContextProvider);
    bool mayMove(String id) =>
        access.allows(HomeOperation.transferDevice, homeId: id);
    if (!mayMove(home.id)) return const SizedBox.shrink();
    final targets = [
      for (final other in widget.homes)
        if (other.id != home.id && mayMove(other.id)) other,
    ];

    Widget note(String text, {Key? key}) => Padding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(text),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.homesMoveSection(home.name)),
        if (targets.isEmpty)
          note(l10n.homesMoveNoTarget, key: const ValueKey('move-no-target'))
        else
          switch (ref.watch(homeDevicesProvider(home.id))) {
            AsyncData(:final value) when value.isEmpty => note(
              l10n.homesMoveEmpty,
            ),
            AsyncData(:final value) => Column(
              children: [
                for (final device in value)
                  MergeSemantics(
                    child: ListTile(
                      key: ValueKey('move-device-${device.id}'),
                      minTileHeight: 56,
                      enabled: !_busy,
                      leading: const Icon(Icons.drive_file_move_outline),
                      title: Text(device.name),
                      subtitle: Text(l10n.homesMoveAction),
                      onTap: () => unawaited(_move(device, targets)),
                    ),
                  ),
              ],
            ),
            AsyncError(:final error) => ErrorState(
              error: error,
              onRetry: () => ref.invalidate(homeDevicesProvider(home.id)),
            ),
            _ => const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Skeleton(child: SkeletonBlock.card(height: 72)),
            ),
          },
      ],
    );
  }
}
