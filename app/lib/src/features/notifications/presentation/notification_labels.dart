import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/theme/gi_tokens.dart';
import 'package:material_ui/material_ui.dart';

String notificationCategoryLabel(
  AppLocalizations l10n,
  NotificationCategory category,
) => switch (category) {
  NotificationCategory.deviceAlarm => l10n.notifCatDeviceAlarm,
  NotificationCategory.deviceConnectivity => l10n.notifCatDeviceConnectivity,
  NotificationCategory.deviceLifecycle => l10n.notifCatDeviceLifecycle,
  NotificationCategory.consumable => l10n.notifCatConsumable,
  NotificationCategory.automation => l10n.notifCatAutomation,
  NotificationCategory.systemUpdate => l10n.notifCatSystemUpdate,
  NotificationCategory.system => l10n.notifCatSystem,
  NotificationCategory.unknown => l10n.notifCatSystem,
};

String notificationSeverityLabel(
  AppLocalizations l10n,
  NotificationSeverity severity,
) => switch (severity) {
  NotificationSeverity.info => l10n.notifSeverityInfo,
  NotificationSeverity.warning => l10n.notifSeverityWarning,
  NotificationSeverity.critical => l10n.notifSeverityCritical,
  NotificationSeverity.unknown => l10n.notifSeverityInfo,
};

Color notificationSeverityColor(
  GiTokens tokens,
  NotificationSeverity severity,
) => switch (severity) {
  NotificationSeverity.critical => tokens.danger,
  NotificationSeverity.warning => tokens.warning,
  NotificationSeverity.info => tokens.teal,
  NotificationSeverity.unknown => tokens.textMuted,
};

IconData notificationSeverityIcon(NotificationSeverity severity) =>
    switch (severity) {
      NotificationSeverity.critical => Icons.error_outline,
      NotificationSeverity.warning => Icons.warning_amber_outlined,
      NotificationSeverity.info => Icons.info_outline,
      NotificationSeverity.unknown => Icons.notifications_outlined,
    };
