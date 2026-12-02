import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/widgets/status_chip.dart';
import 'package:gi_home/src/features/events/domain/events_data.dart';
import 'package:material_ui/material_ui.dart';

/// Words, icon and tone of an event severity. The icon differs per tone
/// group, so colour is never the only signal.
StateLook eventSeverityLook(AppLocalizations l10n, EventSeverity severity) =>
    switch (severity) {
      EventSeverity.trace => (
        label: l10n.eventSeverityTrace,
        icon: Icons.more_horiz,
        tone: StatusTone.neutral,
      ),
      EventSeverity.debug => (
        label: l10n.eventSeverityDebug,
        icon: Icons.bug_report_outlined,
        tone: StatusTone.neutral,
      ),
      EventSeverity.info => (
        label: l10n.eventSeverityInfo,
        icon: Icons.info_outline,
        tone: StatusTone.info,
      ),
      EventSeverity.notice => (
        label: l10n.eventSeverityNotice,
        icon: Icons.notifications_none,
        tone: StatusTone.info,
      ),
      EventSeverity.warning => (
        label: l10n.eventSeverityWarning,
        icon: Icons.warning_amber_outlined,
        tone: StatusTone.warning,
      ),
      EventSeverity.error => (
        label: l10n.eventSeverityError,
        icon: Icons.error_outline,
        tone: StatusTone.danger,
      ),
      EventSeverity.critical => (
        label: l10n.eventSeverityCritical,
        icon: Icons.report_outlined,
        tone: StatusTone.danger,
      ),
      EventSeverity.fatal => (
        label: l10n.eventSeverityFatal,
        icon: Icons.dangerous_outlined,
        tone: StatusTone.danger,
      ),
      EventSeverity.unknown => (
        label: l10n.eventSeverityUnknown,
        icon: Icons.help_outline,
        tone: StatusTone.neutral,
      ),
    };

/// The module of an event in words; a module this app does not know is
/// shown as GI Core sent it.
String eventModuleLabel(AppLocalizations l10n, String module) =>
    switch (module) {
      'NETWORK' => l10n.eventModuleNetwork,
      'WIFI' => l10n.eventModuleWifi,
      'OTA' => l10n.eventModuleOta,
      'SAFETY' => l10n.eventModuleSafety,
      'WATCHDOG' => l10n.eventModuleWatchdog,
      'SENSORS' => l10n.eventModuleSensors,
      'RELAY' => l10n.eventModuleRelay,
      'MODBUS' => l10n.eventModuleModbus,
      'CONFIG' => l10n.eventModuleConfig,
      'SYSTEM' => l10n.eventModuleSystem,
      'HEATING' => l10n.eventModuleHeating,
      'TRANSPORT' => l10n.eventModuleTransport,
      'STORAGE' => l10n.eventModuleStorage,
      'SECURITY' => l10n.eventModuleSecurity,
      _ => module,
    };
