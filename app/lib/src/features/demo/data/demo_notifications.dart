import 'package:gi_core_api/gi_core_api.dart';

/// Stateful in-memory notifications and push installations for DemoCore.
final class DemoNotifications {
  new({required this.homeId, required this.deviceId, DateTime? now}) {
    final base = (now ?? DateTime.now()).toUtc();
    _items.addAll([
      {
        'id': 'demo-n-1',
        'homeId': homeId,
        'category': 'DEVICE_ALARM',
        'severity': 'CRITICAL',
        'source': 'DEVICE_STATE',
        'type': 'boiler.alarm.over_temp',
        'title': 'Kocioł: przekroczona temperatura kotła (przegrzanie)',
        'body': 'Sprawdź kocioł i pompę obiegową.',
        'params': {'deviceName': 'Kocioł', 'bit': 1, 'alarmMask': 2},
        'deviceId': deviceId,
        'entityId': null,
        'automationRuleId': null,
        'occurrenceCount': 2,
        'firstOccurredAt': base
            .subtract(const Duration(minutes: 25))
            .toIso8601String(),
        'lastOccurredAt': base
            .subtract(const Duration(minutes: 5))
            .toIso8601String(),
        'resolvedAt': null,
        'resolvedNote': null,
        'read': false,
        'readAt': null,
      },
      {
        'id': 'demo-n-2',
        'homeId': homeId,
        'category': 'CONSUMABLE',
        'severity': 'WARNING',
        'source': 'DEVICE_STATE',
        'type': 'boiler.fuel.low',
        'title': 'Kocioł: niski poziom paliwa',
        'body': 'Poziom poniżej 15%.',
        'params': {'deviceName': 'Kocioł', 'percent': 12},
        'deviceId': deviceId,
        'entityId': null,
        'automationRuleId': null,
        'occurrenceCount': 1,
        'firstOccurredAt': base
            .subtract(const Duration(hours: 2))
            .toIso8601String(),
        'lastOccurredAt': base
            .subtract(const Duration(hours: 2))
            .toIso8601String(),
        'resolvedAt': null,
        'resolvedNote': null,
        'read': false,
        'readAt': null,
      },
      {
        'id': 'demo-n-3',
        'homeId': homeId,
        'category': 'DEVICE_CONNECTIVITY',
        'severity': 'INFO',
        'source': 'DEVICE_STATE',
        'type': 'device.back_online',
        'title': 'Kocioł: urządzenie znów online',
        'body': '',
        'params': {'deviceName': 'Kocioł'},
        'deviceId': deviceId,
        'entityId': null,
        'automationRuleId': null,
        'occurrenceCount': 1,
        'firstOccurredAt': base
            .subtract(const Duration(hours: 6))
            .toIso8601String(),
        'lastOccurredAt': base
            .subtract(const Duration(hours: 6))
            .toIso8601String(),
        'resolvedAt': base
            .subtract(const Duration(hours: 5, minutes: 55))
            .toIso8601String(),
        'resolvedNote': null,
        'read': true,
        'readAt': base.subtract(const Duration(hours: 5)).toIso8601String(),
      },
    ]);
    for (final category in NotificationCategory.known) {
      _preferences[category.wireValue] = {
        'category': category.wireValue,
        'inAppEnabled': true,
        'pushEnabled': true,
        'minSeverity': 'INFO',
        'quietStartMin': null,
        'quietEndMin': null,
        'utcOffsetMin': 60,
      };
    }
  }

  final String homeId;
  final String deviceId;

  final List<Map<String, Object?>> _items = [];
  final Set<String> _dismissed = {};
  final Map<String, Map<String, Object?>> _preferences = {};
  final List<Map<String, Object?>> _overrides = [];
  final Map<String, Map<String, Object?>> _installations = {};

  Map<String, Object?> list(Map<String, String> query) {
    final unreadOnly = query['unreadOnly'] == 'true';
    final includeResolved = query['includeResolved'] != 'false';
    final category = query['category'];
    final severity = query['severity'];
    final filterHome = query['homeId'];
    final filterDevice = query['deviceId'];
    final filtered = _items.where((item) {
      if (_dismissed.contains(item['id'])) return false;
      if (unreadOnly && item['read'] == true) return false;
      if (!includeResolved && item['resolvedAt'] != null) return false;
      if (category != null && item['category'] != category) return false;
      if (severity != null && item['severity'] != severity) return false;
      if (filterHome != null && item['homeId'] != filterHome) return false;
      if (filterDevice != null && item['deviceId'] != filterDevice) {
        return false;
      }
      return true;
    }).toList();
    return {'items': filtered, 'nextCursor': null};
  }

  Map<String, Object?> unreadCount({String? homeId}) {
    final active = _items.where(
      (item) =>
          !_dismissed.contains(item['id']) &&
          item['read'] != true &&
          (homeId == null || item['homeId'] == homeId),
    );
    return {
      'unread': active.length,
      'unreadCritical': active
          .where((item) => item['severity'] == 'CRITICAL')
          .length,
      'unresolvedUnread': active
          .where((item) => item['resolvedAt'] == null)
          .length,
    };
  }

  bool setRead(String id, {required bool read, required DateTime now}) {
    for (final item in _items) {
      if (item['id'] == id && !_dismissed.contains(id)) {
        item['read'] = read;
        item['readAt'] = read ? now.toUtc().toIso8601String() : null;
        return true;
      }
    }
    return false;
  }

  bool dismiss(String id, {required DateTime now}) {
    if (!setRead(id, read: true, now: now)) return false;
    _dismissed.add(id);
    return true;
  }

  Map<String, Object?> markAllRead({required DateTime now, String? homeId}) {
    var updated = 0;
    for (final item in _items) {
      if (_dismissed.contains(item['id'])) continue;
      if (homeId != null && item['homeId'] != homeId) continue;
      if (item['read'] != true) {
        item['read'] = true;
        item['readAt'] = now.toUtc().toIso8601String();
        updated++;
      }
    }
    return {'updated': updated};
  }

  List<Map<String, Object?>> preferences() =>
      _preferences.values.toList(growable: false);

  List<Map<String, Object?>> updatePreferences(Object? body) {
    if (body is Map<String, Object?> && body['items'] is List) {
      for (final raw in body['items']! as List) {
        if (raw is! Map<String, Object?>) continue;
        final category = raw['category'];
        if (category is! String || !_preferences.containsKey(category)) {
          continue;
        }
        final current = _preferences[category]!;
        for (final key in const [
          'inAppEnabled',
          'pushEnabled',
          'minSeverity',
          'quietStartMin',
          'quietEndMin',
          'utcOffsetMin',
        ]) {
          if (raw.containsKey(key)) current[key] = raw[key];
        }
      }
    }
    return preferences();
  }

  List<Map<String, Object?>> overrides() => List.unmodifiable(_overrides);

  List<Map<String, Object?>> updateOverrides(Object? body) {
    if (body is Map<String, Object?> && body['items'] is List) {
      for (final raw in body['items']! as List) {
        if (raw is! Map<String, Object?>) continue;
        final scopeType = raw['scopeType'];
        if (scopeType is! String) continue;
        final scopeId = scopeType == 'GLOBAL'
            ? '*'
            : '${raw['scopeId'] ?? '*'}';
        final category = '${raw['category'] ?? '*'}';
        final inApp = raw['inAppEnabled'];
        final push = raw['pushEnabled'];
        final minSeverity = raw['minSeverity'];
        _overrides.removeWhere(
          (row) =>
              row['scopeType'] == scopeType &&
              row['scopeId'] == scopeId &&
              row['category'] == category,
        );
        if (inApp != null || push != null || minSeverity != null) {
          _overrides.add({
            'scopeType': scopeType,
            'scopeId': scopeId,
            'category': category,
            'inAppEnabled': inApp,
            'pushEnabled': push,
            'minSeverity': minSeverity,
          });
        }
      }
    }
    return overrides();
  }

  Map<String, Object?> registerInstallation(
    Object? body, {
    required DateTime now,
  }) {
    final map = body is Map<String, Object?> ? body : const <String, Object?>{};
    final installId = '${map['appInstallId'] ?? 'demo-install'}';
    final entry = <String, Object?>{
      'id': 'demo-push-$installId',
      'appInstallId': installId,
      'platform': map['platform'] ?? 'ANDROID',
      'provider': map['provider'] ?? 'FCM',
      'appVersion': map['appVersion'],
      'lastSeenAt': now.toUtc().toIso8601String(),
      'invalidated': false,
    };
    _installations[installId] = entry;
    return entry;
  }

  List<Map<String, Object?>> installations() =>
      _installations.values.toList(growable: false);

  bool removeInstallation(String appInstallId) =>
      _installations.remove(appInstallId) != null;

  Map<String, Object?>? testInstallation(String appInstallId) {
    if (!_installations.containsKey(appInstallId)) return null;
    return const {
      'accepted': true,
      'providerMessageId': 'projects/gi-home-demo/messages/demo-test-1',
    };
  }
}
