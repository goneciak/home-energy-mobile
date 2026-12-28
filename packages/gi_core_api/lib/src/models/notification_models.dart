import 'dart:async';
import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_models.freezed.dart';
part 'notification_models.g.dart';

/// Category of a GI Core notification (contract §5).
@JsonEnum(alwaysCreate: true)
enum NotificationCategory {
  @JsonValue('DEVICE_ALARM')
  deviceAlarm,
  @JsonValue('DEVICE_CONNECTIVITY')
  deviceConnectivity,
  @JsonValue('DEVICE_LIFECYCLE')
  deviceLifecycle,
  @JsonValue('CONSUMABLE')
  consumable,
  @JsonValue('AUTOMATION')
  automation,
  @JsonValue('SYSTEM_UPDATE')
  systemUpdate,
  @JsonValue('SYSTEM')
  system,
  unknown;

  String get wireValue => switch (this) {
    deviceAlarm => 'DEVICE_ALARM',
    deviceConnectivity => 'DEVICE_CONNECTIVITY',
    deviceLifecycle => 'DEVICE_LIFECYCLE',
    consumable => 'CONSUMABLE',
    automation => 'AUTOMATION',
    systemUpdate => 'SYSTEM_UPDATE',
    system => 'SYSTEM',
    unknown => 'UNKNOWN',
  };

  /// The 7 concrete categories defined by the contract.
  static const List<NotificationCategory> known = [
    deviceAlarm,
    deviceConnectivity,
    deviceLifecycle,
    consumable,
    automation,
    systemUpdate,
    system,
  ];

  static NotificationCategory fromWire(String? value) => switch (value) {
    'DEVICE_ALARM' => deviceAlarm,
    'DEVICE_CONNECTIVITY' => deviceConnectivity,
    'DEVICE_LIFECYCLE' => deviceLifecycle,
    'CONSUMABLE' => consumable,
    'AUTOMATION' => automation,
    'SYSTEM_UPDATE' => systemUpdate,
    'SYSTEM' => system,
    _ => unknown,
  };
}

/// Severity of a GI Core notification (`INFO` < `WARNING` < `CRITICAL`).
@JsonEnum(alwaysCreate: true)
enum NotificationSeverity {
  @JsonValue('INFO')
  info,
  @JsonValue('WARNING')
  warning,
  @JsonValue('CRITICAL')
  critical,
  unknown;

  String get wireValue => switch (this) {
    info => 'INFO',
    warning => 'WARNING',
    critical => 'CRITICAL',
    unknown => 'UNKNOWN',
  };

  int get rank => switch (this) {
    info => 0,
    warning => 1,
    critical => 2,
    unknown => -1,
  };

  bool meetsThreshold(NotificationSeverity minSeverity) =>
      rank >= minSeverity.rank;

  static const List<NotificationSeverity> known = [info, warning, critical];

  static NotificationSeverity fromWire(String? value) => switch (value) {
    'INFO' => info,
    'WARNING' => warning,
    'CRITICAL' => critical,
    _ => unknown,
  };
}

/// Scope type of a notification override (`GLOBAL` | `HOME` | `DEVICE`).
@JsonEnum(alwaysCreate: true)
enum NotificationOverrideScope {
  @JsonValue('GLOBAL')
  global,
  @JsonValue('HOME')
  home,
  @JsonValue('DEVICE')
  device,
  unknown;

  String get wireValue => switch (this) {
    global => 'GLOBAL',
    home => 'HOME',
    device => 'DEVICE',
    unknown => 'UNKNOWN',
  };
}

/// One notification item from `GET /api/v1/notifications`.
@freezed
abstract class AppNotification with _$AppNotification {
  const factory({
    required String id,
    @JsonKey(unknownEnumValue: NotificationCategory.unknown)
    required NotificationCategory category,
    @JsonKey(unknownEnumValue: NotificationSeverity.unknown)
    required NotificationSeverity severity,
    required String source,
    required String type,
    required String title,
    required DateTime firstOccurredAt,
    required DateTime lastOccurredAt,
    required bool read,
    @Default('') String body,
    String? homeId,
    @Default(<String, Object?>{}) Map<String, Object?> params,
    String? deviceId,
    String? entityId,
    String? automationRuleId,
    @Default(1) int occurrenceCount,
    DateTime? resolvedAt,
    String? resolvedNote,
    DateTime? readAt,
  }) = _AppNotification;
  const new _();

  factory fromJson(Map<String, dynamic> json) =>
      _$AppNotificationFromJson(json);

  bool get isResolved => resolvedAt != null;
}

/// Paginated response of `GET /api/v1/notifications`.
@freezed
abstract class NotificationsPage with _$NotificationsPage {
  const factory({
    @Default(<AppNotification>[]) List<AppNotification> items,
    String? nextCursor,
  }) = _NotificationsPage;

  factory fromJson(Map<String, dynamic> json) =>
      _$NotificationsPageFromJson(json);
}

/// Response of `GET /api/v1/notifications/unread-count`.
@freezed
abstract class UnreadNotificationsCount with _$UnreadNotificationsCount {
  const factory({
    required int unread,
    required int unreadCritical,
    required int unresolvedUnread,
  }) = _UnreadNotificationsCount;

  factory fromJson(Map<String, dynamic> json) =>
      _$UnreadNotificationsCountFromJson(json);
}

/// Response of `POST /api/v1/notifications/read-all`.
@freezed
abstract class MarkAllReadResult with _$MarkAllReadResult {
  const factory({required int updated}) = _MarkAllReadResult;

  factory fromJson(Map<String, dynamic> json) =>
      _$MarkAllReadResultFromJson(json);
}

/// Per-category preference from `GET|PUT /api/v1/notifications/preferences`.
@freezed
abstract class NotificationPreference with _$NotificationPreference {
  const factory({
    @JsonKey(unknownEnumValue: NotificationCategory.unknown)
    required NotificationCategory category,
    required bool inAppEnabled,
    required bool pushEnabled,
    @JsonKey(unknownEnumValue: NotificationSeverity.unknown)
    required NotificationSeverity minSeverity,
    int? quietStartMin,
    int? quietEndMin,
    @Default(0) int utcOffsetMin,
  }) = _NotificationPreference;

  factory fromJson(Map<String, dynamic> json) =>
      _$NotificationPreferenceFromJson(json);
}

/// One patch entry sent in `PUT /api/v1/notifications/preferences`.
/// Only fields explicitly supplied are serialized, so unspecified fields stay
/// unchanged on the server.
class NotificationPreferencePatch {
  const new({
    required this.category,
    this.inAppEnabled,
    this.pushEnabled,
    this.minSeverity,
    this.quietStartMin,
    this.quietEndMin,
    this.clearQuietHours = false,
    this.utcOffsetMin,
  });

  final NotificationCategory category;
  final bool? inAppEnabled;
  final bool? pushEnabled;
  final NotificationSeverity? minSeverity;
  final int? quietStartMin;
  final int? quietEndMin;
  final bool clearQuietHours;
  final int? utcOffsetMin;

  Map<String, Object?> toJson() => {
    'category': category.wireValue,
    if (inAppEnabled != null) 'inAppEnabled': inAppEnabled,
    if (pushEnabled != null) 'pushEnabled': pushEnabled,
    if (minSeverity != null) 'minSeverity': minSeverity!.wireValue,
    if (clearQuietHours) ...{
      'quietStartMin': null,
      'quietEndMin': null,
    } else ...{
      if (quietStartMin != null) 'quietStartMin': quietStartMin,
      if (quietEndMin != null) 'quietEndMin': quietEndMin,
    },
    if (utcOffsetMin != null) 'utcOffsetMin': utcOffsetMin,
  };
}

/// One scope override returned by `GET|PUT /api/v1/notifications/overrides`.
@freezed
abstract class NotificationOverride with _$NotificationOverride {
  const factory({
    @JsonKey(unknownEnumValue: NotificationOverrideScope.unknown)
    required NotificationOverrideScope scopeType,
    required String scopeId,
    required String category,
    bool? inAppEnabled,
    bool? pushEnabled,
    @JsonKey(unknownEnumValue: NotificationSeverity.unknown)
    NotificationSeverity? minSeverity,
  }) = _NotificationOverride;

  factory fromJson(Map<String, dynamic> json) =>
      _$NotificationOverrideFromJson(json);
}

/// Input entry sent in `PUT /api/v1/notifications/overrides`.
///
/// Omits `scopeId` when `scopeType == GLOBAL` (contract §4.2) and always
/// writes explicit `null` for `inAppEnabled`, `pushEnabled`, and `minSeverity`
/// so clearing an override removes the row on the server.
class NotificationOverrideInput {
  const new({
    required this.scopeType,
    this.scopeId,
    this.category = '*',
    this.inAppEnabled,
    this.pushEnabled,
    this.minSeverity,
  });

  final NotificationOverrideScope scopeType;
  final String? scopeId;
  final String category;
  final bool? inAppEnabled;
  final bool? pushEnabled;
  final NotificationSeverity? minSeverity;

  Map<String, Object?> toJson() => {
    'scopeType': scopeType.wireValue,
    if (scopeType != NotificationOverrideScope.global && scopeId != null)
      'scopeId': scopeId,
    'category': category,
    'inAppEnabled': inAppEnabled,
    'pushEnabled': pushEnabled,
    'minSeverity': minSeverity?.wireValue,
  };
}

/// Event kind delivered on `GET /api/v1/notifications/stream` (SSE).
enum NotificationStreamKind {
  created,
  updated,
  resolved,
  read,
  keepalive,
  unknown;

  static NotificationStreamKind fromWire(String? value) => switch (value) {
    'created' => created,
    'updated' => updated,
    'resolved' => resolved,
    'read' => read,
    'keepalive' => keepalive,
    _ => unknown,
  };
}

/// One event parsed from the notifications SSE stream.
@immutable
final class NotificationStreamEvent {
  const new(this.kind);

  final NotificationStreamKind kind;

  @override
  bool operator ==(Object other) =>
      other is NotificationStreamEvent && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;

  @override
  String toString() => 'NotificationStreamEvent(${kind.name})';
}

/// Parses SSE byte chunks from `GET /api/v1/notifications/stream` into
/// [NotificationStreamEvent] values.
Stream<NotificationStreamEvent> parseNotificationSseStream(
  Stream<List<int>> bytes,
) async* {
  String? currentEvent;
  final dataLines = <String>[];

  await for (final line
      in bytes.transform(utf8.decoder).transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (currentEvent == 'keepalive') {
        yield const NotificationStreamEvent(NotificationStreamKind.keepalive);
      } else if (dataLines.isNotEmpty) {
        final raw = dataLines.join('\n').trim();
        final kind = _parseKind(raw);
        if (kind != null) yield NotificationStreamEvent(kind);
      }
      currentEvent = null;
      dataLines.clear();
      continue;
    }
    if (line.startsWith(':')) continue;
    if (line.startsWith('event:')) {
      currentEvent = line.substring(6).trim();
    } else if (line.startsWith('data:')) {
      dataLines.add(line.substring(5).trimLeft());
    }
  }
  if (currentEvent == 'keepalive') {
    yield const NotificationStreamEvent(NotificationStreamKind.keepalive);
  } else if (dataLines.isNotEmpty) {
    final raw = dataLines.join('\n').trim();
    final kind = _parseKind(raw);
    if (kind != null) yield NotificationStreamEvent(kind);
  }
}

NotificationStreamKind? _parseKind(String raw) {
  if (raw.isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      final kind = decoded['kind'];
      if (kind is String) return NotificationStreamKind.fromWire(kind);
    }
  } on FormatException {
    return null;
  }
  return null;
}
