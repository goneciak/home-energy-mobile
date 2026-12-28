// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_AppNotification', json, ($checkedConvert) {
      final val = _AppNotification(
        id: $checkedConvert('id', (v) => v as String),
        category: $checkedConvert(
          'category',
          (v) => $enumDecode(
            _$NotificationCategoryEnumMap,
            v,
            unknownValue: NotificationCategory.unknown,
          ),
        ),
        severity: $checkedConvert(
          'severity',
          (v) => $enumDecode(
            _$NotificationSeverityEnumMap,
            v,
            unknownValue: NotificationSeverity.unknown,
          ),
        ),
        source: $checkedConvert('source', (v) => v as String),
        type: $checkedConvert('type', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        firstOccurredAt: $checkedConvert(
          'firstOccurredAt',
          (v) => DateTime.parse(v as String),
        ),
        lastOccurredAt: $checkedConvert(
          'lastOccurredAt',
          (v) => DateTime.parse(v as String),
        ),
        read: $checkedConvert('read', (v) => v as bool),
        body: $checkedConvert('body', (v) => v as String? ?? ''),
        homeId: $checkedConvert('homeId', (v) => v as String?),
        params: $checkedConvert(
          'params',
          (v) => v as Map<String, dynamic>? ?? const <String, Object?>{},
        ),
        deviceId: $checkedConvert('deviceId', (v) => v as String?),
        entityId: $checkedConvert('entityId', (v) => v as String?),
        automationRuleId: $checkedConvert(
          'automationRuleId',
          (v) => v as String?,
        ),
        occurrenceCount: $checkedConvert(
          'occurrenceCount',
          (v) => (v as num?)?.toInt() ?? 1,
        ),
        resolvedAt: $checkedConvert(
          'resolvedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        resolvedNote: $checkedConvert('resolvedNote', (v) => v as String?),
        readAt: $checkedConvert(
          'readAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AppNotificationToJson(_AppNotification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': _$NotificationCategoryEnumMap[instance.category]!,
      'severity': _$NotificationSeverityEnumMap[instance.severity]!,
      'source': instance.source,
      'type': instance.type,
      'title': instance.title,
      'firstOccurredAt': instance.firstOccurredAt.toIso8601String(),
      'lastOccurredAt': instance.lastOccurredAt.toIso8601String(),
      'read': instance.read,
      'body': instance.body,
      'homeId': instance.homeId,
      'params': instance.params,
      'deviceId': instance.deviceId,
      'entityId': instance.entityId,
      'automationRuleId': instance.automationRuleId,
      'occurrenceCount': instance.occurrenceCount,
      'resolvedAt': instance.resolvedAt?.toIso8601String(),
      'resolvedNote': instance.resolvedNote,
      'readAt': instance.readAt?.toIso8601String(),
    };

const _$NotificationCategoryEnumMap = {
  NotificationCategory.deviceAlarm: 'DEVICE_ALARM',
  NotificationCategory.deviceConnectivity: 'DEVICE_CONNECTIVITY',
  NotificationCategory.deviceLifecycle: 'DEVICE_LIFECYCLE',
  NotificationCategory.consumable: 'CONSUMABLE',
  NotificationCategory.automation: 'AUTOMATION',
  NotificationCategory.systemUpdate: 'SYSTEM_UPDATE',
  NotificationCategory.system: 'SYSTEM',
  NotificationCategory.unknown: 'unknown',
};

const _$NotificationSeverityEnumMap = {
  NotificationSeverity.info: 'INFO',
  NotificationSeverity.warning: 'WARNING',
  NotificationSeverity.critical: 'CRITICAL',
  NotificationSeverity.unknown: 'unknown',
};

_NotificationsPage _$NotificationsPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_NotificationsPage', json, ($checkedConvert) {
      final val = _NotificationsPage(
        items: $checkedConvert(
          'items',
          (v) =>
              (v as List<dynamic>?)
                  ?.map(
                    (e) => AppNotification.fromJson(e as Map<String, dynamic>),
                  )
                  .toList() ??
              const <AppNotification>[],
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$NotificationsPageToJson(_NotificationsPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };

_UnreadNotificationsCount _$UnreadNotificationsCountFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_UnreadNotificationsCount', json, ($checkedConvert) {
  final val = _UnreadNotificationsCount(
    unread: $checkedConvert('unread', (v) => (v as num).toInt()),
    unreadCritical: $checkedConvert(
      'unreadCritical',
      (v) => (v as num).toInt(),
    ),
    unresolvedUnread: $checkedConvert(
      'unresolvedUnread',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$UnreadNotificationsCountToJson(
  _UnreadNotificationsCount instance,
) => <String, dynamic>{
  'unread': instance.unread,
  'unreadCritical': instance.unreadCritical,
  'unresolvedUnread': instance.unresolvedUnread,
};

_MarkAllReadResult _$MarkAllReadResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_MarkAllReadResult', json, ($checkedConvert) {
      final val = _MarkAllReadResult(
        updated: $checkedConvert('updated', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$MarkAllReadResultToJson(_MarkAllReadResult instance) =>
    <String, dynamic>{'updated': instance.updated};

_NotificationPreference _$NotificationPreferenceFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_NotificationPreference', json, ($checkedConvert) {
  final val = _NotificationPreference(
    category: $checkedConvert(
      'category',
      (v) => $enumDecode(
        _$NotificationCategoryEnumMap,
        v,
        unknownValue: NotificationCategory.unknown,
      ),
    ),
    inAppEnabled: $checkedConvert('inAppEnabled', (v) => v as bool),
    pushEnabled: $checkedConvert('pushEnabled', (v) => v as bool),
    minSeverity: $checkedConvert(
      'minSeverity',
      (v) => $enumDecode(
        _$NotificationSeverityEnumMap,
        v,
        unknownValue: NotificationSeverity.unknown,
      ),
    ),
    quietStartMin: $checkedConvert(
      'quietStartMin',
      (v) => (v as num?)?.toInt(),
    ),
    quietEndMin: $checkedConvert('quietEndMin', (v) => (v as num?)?.toInt()),
    utcOffsetMin: $checkedConvert(
      'utcOffsetMin',
      (v) => (v as num?)?.toInt() ?? 0,
    ),
  );
  return val;
});

Map<String, dynamic> _$NotificationPreferenceToJson(
  _NotificationPreference instance,
) => <String, dynamic>{
  'category': _$NotificationCategoryEnumMap[instance.category]!,
  'inAppEnabled': instance.inAppEnabled,
  'pushEnabled': instance.pushEnabled,
  'minSeverity': _$NotificationSeverityEnumMap[instance.minSeverity]!,
  'quietStartMin': instance.quietStartMin,
  'quietEndMin': instance.quietEndMin,
  'utcOffsetMin': instance.utcOffsetMin,
};

_NotificationOverride _$NotificationOverrideFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_NotificationOverride', json, ($checkedConvert) {
  final val = _NotificationOverride(
    scopeType: $checkedConvert(
      'scopeType',
      (v) => $enumDecode(
        _$NotificationOverrideScopeEnumMap,
        v,
        unknownValue: NotificationOverrideScope.unknown,
      ),
    ),
    scopeId: $checkedConvert('scopeId', (v) => v as String),
    category: $checkedConvert('category', (v) => v as String),
    inAppEnabled: $checkedConvert('inAppEnabled', (v) => v as bool?),
    pushEnabled: $checkedConvert('pushEnabled', (v) => v as bool?),
    minSeverity: $checkedConvert(
      'minSeverity',
      (v) => $enumDecodeNullable(
        _$NotificationSeverityEnumMap,
        v,
        unknownValue: NotificationSeverity.unknown,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$NotificationOverrideToJson(
  _NotificationOverride instance,
) => <String, dynamic>{
  'scopeType': _$NotificationOverrideScopeEnumMap[instance.scopeType]!,
  'scopeId': instance.scopeId,
  'category': instance.category,
  'inAppEnabled': instance.inAppEnabled,
  'pushEnabled': instance.pushEnabled,
  'minSeverity': _$NotificationSeverityEnumMap[instance.minSeverity],
};

const _$NotificationOverrideScopeEnumMap = {
  NotificationOverrideScope.global: 'GLOBAL',
  NotificationOverrideScope.home: 'HOME',
  NotificationOverrideScope.device: 'DEVICE',
  NotificationOverrideScope.unknown: 'unknown',
};
