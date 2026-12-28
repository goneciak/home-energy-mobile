import 'package:gi_core_api/gi_core_api.dart';
import 'package:meta/meta.dart';

/// Effective resolved notification rule for one
/// `(category, homeId?, deviceId?)` calculated field by field per contract §4:
/// `category preference -> GLOBAL -> HOME -> DEVICE`, where a row matching
/// the exact category beats `*` within the same scope.
@immutable
final class EffectiveNotificationSetting {
  const new({
    required this.inAppEnabled,
    required this.pushEnabled,
    required this.minSeverity,
    this.quietStartMin,
    this.quietEndMin,
    this.utcOffsetMin = 0,
  });

  /// Resolves the effective setting for [category] and optional [homeId] /
  /// [deviceId]. Defaults when no rows exist: everything enabled, threshold
  /// `INFO`.
  factory resolve({
    required NotificationCategory category,
    required List<NotificationPreference> preferences,
    required List<NotificationOverride> overrides,
    String? homeId,
    String? deviceId,
  }) {
    var inApp = true;
    var push = true;
    var minSeverity = NotificationSeverity.info;
    int? quietStart;
    int? quietEnd;
    var utcOffset = 0;

    final pref = preferences.where((p) => p.category == category).firstOrNull;
    if (pref != null) {
      inApp = pref.inAppEnabled;
      push = pref.pushEnabled;
      minSeverity = pref.minSeverity == NotificationSeverity.unknown
          ? NotificationSeverity.info
          : pref.minSeverity;
      quietStart = pref.quietStartMin;
      quietEnd = pref.quietEndMin;
      utcOffset = pref.utcOffsetMin;
    }

    void apply(NotificationOverride row) {
      if (row.inAppEnabled != null) inApp = row.inAppEnabled!;
      if (row.pushEnabled != null) push = row.pushEnabled!;
      if (row.minSeverity != null &&
          row.minSeverity != NotificationSeverity.unknown) {
        minSeverity = row.minSeverity!;
      }
    }

    void applyScope(NotificationOverrideScope scope, String scopeId) {
      final wildcard = overrides
          .where(
            (o) =>
                o.scopeType == scope &&
                o.scopeId == scopeId &&
                o.category == '*',
          )
          .firstOrNull;
      if (wildcard != null) apply(wildcard);
      final specific = overrides
          .where(
            (o) =>
                o.scopeType == scope &&
                o.scopeId == scopeId &&
                o.category == category.wireValue,
          )
          .firstOrNull;
      if (specific != null) apply(specific);
    }

    applyScope(NotificationOverrideScope.global, '*');
    if (homeId != null) {
      applyScope(NotificationOverrideScope.home, homeId);
    }
    if (deviceId != null) {
      applyScope(NotificationOverrideScope.device, deviceId);
    }

    return EffectiveNotificationSetting(
      inAppEnabled: inApp,
      pushEnabled: push,
      minSeverity: minSeverity,
      quietStartMin: quietStart,
      quietEndMin: quietEnd,
      utcOffsetMin: utcOffset,
    );
  }

  final bool inAppEnabled;
  final bool pushEnabled;
  final NotificationSeverity minSeverity;
  final int? quietStartMin;
  final int? quietEndMin;
  final int utcOffsetMin;

  /// Whether a push of [severity] would be delivered (ignoring quiet hours
  /// for `CRITICAL`, per contract §4).
  bool allowsPush(NotificationSeverity severity) =>
      pushEnabled && severity.meetsThreshold(minSeverity);

  /// Whether quiet hours are configured for this category.
  bool get hasQuietHours => quietStartMin != null && quietEndMin != null;
}

/// Formats minutes since midnight (0..1439) as `HH:mm`.
String formatMinutesOfDay(int minutes) {
  final clamped = minutes.clamp(0, 1439);
  final h = (clamped ~/ 60).toString().padLeft(2, '0');
  final m = (clamped % 60).toString().padLeft(2, '0');
  return '$h:$m';
}
