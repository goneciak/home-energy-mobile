import 'package:gi_core_api/gi_core_api.dart';

/// Classification of a notification machine `type` (contract §7).
enum NotificationKind { alarm, event, general }

/// Classifies a notification `type` string so detail views can display
/// alarm or event context without dedicated deep-link paths.
NotificationKind classifyNotificationType(String? type) {
  if (type == null || type.isEmpty) return NotificationKind.general;
  if (type.startsWith('boiler.alarm.') ||
      type.startsWith('device.state.') ||
      type.startsWith('device.fault.')) {
    return NotificationKind.alarm;
  }
  if (type.startsWith('device.event.')) return NotificationKind.event;
  return NotificationKind.general;
}

/// Resolves a user-facing title for [notification], falling back to the
/// server's [AppNotification.title] when `type` is custom or unknown.
String localizedNotificationTitle(
  AppNotification notification, {
  required bool isEnglish,
}) {
  if (!isEnglish) return notification.title;
  final device = '${notification.params['deviceName'] ?? ''}'.trim();
  final prefix = device.isEmpty ? '' : '$device: ';
  return switch (notification.type) {
    'boiler.alarm.over_temp' => '${prefix}boiler over-temperature alarm',
    'boiler.alarm.sensor_failure' => '${prefix}sensor failure alarm',
    'boiler.alarm.feeder_overheat' => '${prefix}feeder overheat alarm',
    'boiler.alarm.valve_interlock' => '${prefix}valve interlock alarm',
    'boiler.alarm.critical_temp' => '${prefix}critical temperature alarm',
    'boiler.alarm.combustion_outage' => '${prefix}combustion outage alarm',
    'boiler.alarm.fuel_empty' => '${prefix}fuel empty',
    'boiler.alarm.ignition_failed' => '${prefix}ignition failed',
    'device.fault.active' => '${prefix}active fault',
    'device.state.fault' => '${prefix}entered FAULT state',
    'device.state.safe_mode' => '${prefix}entered SAFE_MODE',
    'boiler.fuel.low' => '${prefix}low fuel level',
    'device.offline' => '${prefix}device offline',
    'device.back_online' => '${prefix}device back online',
    'boiler.room_controller.lost' => '${prefix}room controller lost',
    'device.restarted' => '${prefix}device restarted',
    'device.firmware.update_available' => '${prefix}firmware update available',
    'device.firmware.updated' => '${prefix}firmware updated',
    'device.firmware.update_failed' => '${prefix}firmware update failed',
    'system.update.available' => 'System update available',
    _ => notification.title,
  };
}
