import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before "Zmień urządzenie" ends the demo.
Future<bool> confirmChangeAppliance(
  BuildContext context, {
  required String applianceLabel,
  required bool canLogOut,
}) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.settingsChangeApplianceConfirmTitle),
      content: Text(
        canLogOut
            ? l10n.settingsChangeApplianceConfirmBody(applianceLabel)
            : l10n.settingsChangeApplianceConfirmBodyNoLogout(applianceLabel),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.settingsChangeAppliance),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// What removing a saved appliance does about its session.
enum RemovalSignOut {
  /// Signed in: logged out first.
  now,

  /// Not in use: a logout is attempted with the stored session.
  attempt,

  /// It cannot be logged out now.
  none,
}

/// Asks before [applianceLabel] and its data are removed from this phone.
Future<bool> confirmRemoveInstance(
  BuildContext context, {
  required String applianceLabel,
  required RemovalSignOut signOut,
}) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.instancesRemoveTitle),
      content: SingleChildScrollView(
        child: Text(switch (signOut) {
          RemovalSignOut.now => l10n.instancesRemoveBody(applianceLabel),
          RemovalSignOut.attempt => l10n.instancesRemoveBodyTry(applianceLabel),
          RemovalSignOut.none => l10n.instancesRemoveBodyNoLogout(
            applianceLabel,
          ),
        }),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.instancesRemove),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
