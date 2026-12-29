import 'package:gi_core_api/gi_core_api.dart';
import 'package:meta/meta.dart';

/// Parsed destination of a push notification tap or `gihome://` link
/// (contract §7).
@immutable
sealed class PushDeepLink {
  const new _({
    this.notificationId,
    this.severity,
    this.type,
    this.category,
    this.rawLink,
  });

  /// Parses an FCM / APNs `data` payload map.
  factory fromData(Map<String, Object?> data) {
    String? str(String key) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
      return null;
    }

    final notificationId = str('notificationId');
    final severity = switch (str('severity')) {
      final raw? => NotificationSeverity.fromWire(raw),
      null => null,
    };
    final type = str('type');
    final category = switch (str('category')) {
      final raw? => NotificationCategory.fromWire(raw),
      null => null,
    };
    final link = str('link');

    if (link != null) {
      return parseUri(
        link,
        notificationId: notificationId,
        severity: severity,
        type: type,
        category: category,
      );
    }
    final homeId = str('homeId');
    final deviceId = str('deviceId');
    if (homeId != null && deviceId != null) {
      return DevicePushDeepLink(
        homeId: homeId,
        deviceId: deviceId,
        notificationId: notificationId,
        severity: severity,
        type: type,
        category: category,
      );
    }
    if (notificationId != null) {
      return NotificationDetailDeepLink(
        targetNotificationId: notificationId,
        notificationId: notificationId,
        severity: severity,
        type: type,
        category: category,
      );
    }
    return NotificationsListDeepLink(
      notificationId: notificationId,
      severity: severity,
      type: type,
      category: category,
    );
  }

  final String? notificationId;
  final NotificationSeverity? severity;
  final String? type;
  final NotificationCategory? category;
  final String? rawLink;

  /// Parses a `gihome://` URI string according to contract §7:
  /// - `gihome://home/<homeId>/device/<deviceId>`
  /// - `gihome://notifications/<notificationId>`
  /// - `gihome://settings/notifications`
  /// Any unknown or malformed link falls back to [NotificationsListDeepLink].
  static PushDeepLink parseUri(
    String raw, {
    String? notificationId,
    NotificationSeverity? severity,
    String? type,
    NotificationCategory? category,
  }) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme.toLowerCase() != 'gihome') {
      return NotificationsListDeepLink(
        notificationId: notificationId,
        severity: severity,
        type: type,
        category: category,
        rawLink: raw,
      );
    }
    final segments = [
      if (uri.host.isNotEmpty) uri.host,
      ...uri.pathSegments.where((s) => s.isNotEmpty),
    ];
    if (segments.length == 4 &&
        segments[0] == 'home' &&
        segments[2] == 'device') {
      return DevicePushDeepLink(
        homeId: segments[1],
        deviceId: segments[3],
        notificationId: notificationId,
        severity: severity,
        type: type,
        category: category,
        rawLink: raw,
      );
    }
    if (segments.length == 2 && segments[0] == 'notifications') {
      return NotificationDetailDeepLink(
        targetNotificationId: segments[1],
        notificationId: notificationId ?? segments[1],
        severity: severity,
        type: type,
        category: category,
        rawLink: raw,
      );
    }
    if (segments.length == 2 &&
        segments[0] == 'settings' &&
        segments[1] == 'notifications') {
      return NotificationSettingsDeepLink(
        notificationId: notificationId,
        severity: severity,
        type: type,
        category: category,
        rawLink: raw,
      );
    }
    return NotificationsListDeepLink(
      notificationId: notificationId,
      severity: severity,
      type: type,
      category: category,
      rawLink: raw,
    );
  }
}

/// `gihome://home/<homeId>/device/<deviceId>`
final class DevicePushDeepLink extends PushDeepLink {
  const new({
    required this.homeId,
    required this.deviceId,
    super.notificationId,
    super.severity,
    super.type,
    super.category,
    super.rawLink,
  }) : super._();

  final String homeId;
  final String deviceId;

  @override
  bool operator ==(Object other) =>
      other is DevicePushDeepLink &&
      other.homeId == homeId &&
      other.deviceId == deviceId &&
      other.notificationId == notificationId;

  @override
  int get hashCode => Object.hash(homeId, deviceId, notificationId);
}

/// `gihome://notifications/<notificationId>`
final class NotificationDetailDeepLink extends PushDeepLink {
  const new({
    required this.targetNotificationId,
    super.notificationId,
    super.severity,
    super.type,
    super.category,
    super.rawLink,
  }) : super._();

  final String targetNotificationId;

  @override
  bool operator ==(Object other) =>
      other is NotificationDetailDeepLink &&
      other.targetNotificationId == targetNotificationId;

  @override
  int get hashCode => targetNotificationId.hashCode;
}

/// `gihome://settings/notifications`
final class NotificationSettingsDeepLink extends PushDeepLink {
  const new({
    super.notificationId,
    super.severity,
    super.type,
    super.category,
    super.rawLink,
  }) : super._();

  @override
  bool operator ==(Object other) => other is NotificationSettingsDeepLink;

  @override
  int get hashCode => (NotificationSettingsDeepLink).hashCode;
}

/// Fallback when a link is unknown or points to an unavailable resource.
final class NotificationsListDeepLink extends PushDeepLink {
  const new({
    super.notificationId,
    super.severity,
    super.type,
    super.category,
    super.rawLink,
  }) : super._();

  @override
  bool operator ==(Object other) => other is NotificationsListDeepLink;

  @override
  int get hashCode => (NotificationsListDeepLink).hashCode;
}
