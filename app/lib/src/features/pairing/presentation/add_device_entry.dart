import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/features/pairing/application/pairing_providers.dart';
import 'package:gi_home/src/features/pairing/domain/pairing_flow.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Where an [AddDeviceEntry] is shown, by the state of the pairing.
enum AddDeviceEntryShown {
  always,

  /// While a pairing is open or its result was not seen yet.
  onlyOpen,

  /// Otherwise: for a screen that also has an [onlyOpen] entry.
  onlyIdle,
}

/// The way to "Add device", shown to whoever may pair one in the active
/// home. It says whether a pairing is open or how it ended, until that was
/// seen.
class AddDeviceEntry extends ConsumerWidget {
  const new({this.shown = AddDeviceEntryShown.always, super.key});

  final AddDeviceEntryShown shown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(pairingAllowedProvider)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final flow = ref.watch(pairingControllerProvider);
    final idle = flow is PairingForm;
    if (shown ==
        (idle ? AddDeviceEntryShown.onlyOpen : AddDeviceEntryShown.onlyIdle)) {
      return const SizedBox.shrink();
    }
    final (icon, title, subtitle) = switch (flow) {
      PairingForm() => (
        Icons.add_link,
        l10n.pairingTitle,
        l10n.pairingSubtitle,
      ),
      PairingWaiting() => (
        Icons.sync,
        l10n.pairingOpenTitle,
        l10n.pairingOpenSubtitle,
      ),
      PairingDone() => (
        Icons.check_circle_outline,
        l10n.pairingDoneTitle,
        l10n.pairingDoneSubtitle,
      ),
      PairingEnded() => (
        Icons.info_outline,
        l10n.pairingEndedTitle,
        l10n.pairingEndedSubtitle,
      ),
    };
    return ListTile(
      minTileHeight: 56,
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.go(AppRoutes.addDevice),
    );
  }
}
