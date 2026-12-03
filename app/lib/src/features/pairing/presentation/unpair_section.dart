import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:gi_home/src/core/widgets/localized_snack_bar.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/presentation/home_bound.dart';
import 'package:gi_home/src/features/pairing/application/pairing_providers.dart';
import 'package:material_ui/material_ui.dart';

/// "Unpair" on the details of a GI Edge device, for whoever may manage it,
/// behind a confirmation that says what happens.
class UnpairSection extends ConsumerStatefulWidget {
  const new({required this.device, super.key});

  final DeviceDetail device;

  @override
  ConsumerState<UnpairSection> createState() => _UnpairSectionState();
}

class _UnpairSectionState extends ConsumerState<UnpairSection> {
  bool _busy = false;

  Future<void> _unpair() async {
    final device = widget.device;
    final messenger = ScaffoldMessenger.of(context);
    final unpairing = ref.read(deviceUnpairingProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => HomeBound(
        child: AlertDialog(
          scrollable: true,
          title: Text(context.l10n.unpairConfirmTitle(device.name)),
          content: Text(context.l10n.unpairConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.actionCancel),
            ),
            FilledButton(
              key: const ValueKey('unpair-confirm'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(context.l10n.unpairAction),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    final outcome = await unpairing.unpair(device.id, homeId: device.homeId);
    if (mounted) setState(() => _busy = false);
    if (outcome == null) return;
    final result = outcome.result;
    final failure = outcome.failure;
    // The section may be gone by now: the device is no longer a GI Edge one.
    final revoked = result?.cloudIdentityRevoked ?? true;
    messenger.showSnackBar(
      failure == null && revoked
          ? localizedSnackBar((l10n) => l10n.unpairDone)
          : SnackBar(
              duration: const Duration(days: 1),
              showCloseIcon: true,
              content: Builder(
                builder: (context) => Text(
                  failure == null
                      ? context.l10n.unpairDoneCloudPending
                      : leavesOutcomeUnknown(failure)
                      ? context.l10n.unpairUnknown
                      : failureMessage(context.l10n, failure),
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final device = widget.device;
    if (device.communicationMode != CommunicationMode.giEdgeV1 ||
        !ref.watch(unpairAllowedProvider(device.homeId))) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return ListTile(
      key: const ValueKey('device-unpair'),
      enabled: !_busy,
      leading: Icon(Icons.link_off, color: GiTokens.of(context).warning),
      title: Text(l10n.unpairAction),
      subtitle: Text(l10n.unpairSubtitle),
      onTap: _busy ? null : () => unawaited(_unpair()),
    );
  }
}
