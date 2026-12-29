import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/notifications/domain/effective_notification_preference.dart';
import 'package:gi_home/src/features/notifications/domain/notification_deep_link.dart';
import 'package:gi_home/src/features/notifications/domain/notification_localization.dart';
import 'package:gi_home/src/features/notifications/domain/push_registration_state.dart';

void main() {
  group('PushDeepLink', () {
    test('parses device link', () {
      final link = PushDeepLink.parseUri(
        'gihome://home/h1/device/d1',
        notificationId: 'n1',
      );
      expect(
        link,
        const DevicePushDeepLink(
          homeId: 'h1',
          deviceId: 'd1',
          notificationId: 'n1',
        ),
      );
    });

    test('parses notification detail link', () {
      final link = PushDeepLink.parseUri('gihome://notifications/n42');
      expect(
        link,
        const NotificationDetailDeepLink(
          targetNotificationId: 'n42',
          notificationId: 'n42',
        ),
      );
    });

    test('parses settings link', () {
      final link = PushDeepLink.parseUri('gihome://settings/notifications');
      expect(link, const NotificationSettingsDeepLink());
    });

    test('falls back to notifications list for unknown or invalid URI', () {
      expect(
        PushDeepLink.parseUri('https://example.com/foo'),
        const NotificationsListDeepLink(),
      );
      expect(
        PushDeepLink.parseUri('gihome://unknown/route'),
        const NotificationsListDeepLink(),
      );
    });

    test('fromData resolves link, device fallback, and notificationId', () {
      expect(
        PushDeepLink.fromData(const {
          'link': 'gihome://settings/notifications',
          'type': 'push.test',
        }),
        const NotificationSettingsDeepLink(),
      );
      expect(
        PushDeepLink.fromData(const {'homeId': 'h1', 'deviceId': 'd2'}),
        const DevicePushDeepLink(homeId: 'h1', deviceId: 'd2'),
      );
      expect(
        PushDeepLink.fromData(const {'notificationId': 'n9'}),
        const NotificationDetailDeepLink(
          targetNotificationId: 'n9',
          notificationId: 'n9',
        ),
      );
      expect(
        PushDeepLink.fromData(const {}),
        const NotificationsListDeepLink(),
      );
    });
  });

  group('EffectiveNotificationSetting', () {
    test('defaults to enabled INFO when no rows exist', () {
      final effective = EffectiveNotificationSetting.resolve(
        category: NotificationCategory.deviceAlarm,
        preferences: const [],
        overrides: const [],
      );
      expect(effective.inAppEnabled, isTrue);
      expect(effective.pushEnabled, isTrue);
      expect(effective.minSeverity, NotificationSeverity.info);
      expect(effective.allowsPush(NotificationSeverity.info), isTrue);
      expect(effective.hasQuietHours, isFalse);
    });

    test('applies category -> GLOBAL -> HOME -> DEVICE precedence', () {
      final effective = EffectiveNotificationSetting.resolve(
        category: NotificationCategory.deviceAlarm,
        homeId: 'h1',
        deviceId: 'd1',
        preferences: const [
          NotificationPreference(
            category: NotificationCategory.deviceAlarm,
            inAppEnabled: true,
            pushEnabled: true,
            minSeverity: NotificationSeverity.info,
            quietStartMin: 1320,
            quietEndMin: 360,
            utcOffsetMin: 60,
          ),
        ],
        overrides: const [
          NotificationOverride(
            scopeType: NotificationOverrideScope.global,
            scopeId: '*',
            category: '*',
            pushEnabled: false,
          ),
          NotificationOverride(
            scopeType: NotificationOverrideScope.home,
            scopeId: 'h1',
            category: '*',
            minSeverity: NotificationSeverity.warning,
          ),
          NotificationOverride(
            scopeType: NotificationOverrideScope.device,
            scopeId: 'd1',
            category: 'DEVICE_ALARM',
            pushEnabled: true,
            minSeverity: NotificationSeverity.critical,
          ),
        ],
      );
      expect(effective.pushEnabled, isTrue);
      expect(effective.minSeverity, NotificationSeverity.critical);
      expect(effective.allowsPush(NotificationSeverity.warning), isFalse);
      expect(effective.allowsPush(NotificationSeverity.critical), isTrue);
      expect(effective.hasQuietHours, isTrue);
    });

    test('formatMinutesOfDay pads hours and minutes', () {
      expect(formatMinutesOfDay(0), '00:00');
      expect(formatMinutesOfDay(360), '06:00');
      expect(formatMinutesOfDay(1320), '22:00');
    });
  });

  group('notification_localization', () {
    test('classifies alarm, event, and general types', () {
      expect(
        classifyNotificationType('boiler.alarm.over_temp'),
        NotificationKind.alarm,
      );
      expect(
        classifyNotificationType('device.state.fault'),
        NotificationKind.alarm,
      );
      expect(
        classifyNotificationType('device.event.boiler.e01'),
        NotificationKind.event,
      );
      expect(
        classifyNotificationType('system.update.available'),
        NotificationKind.general,
      );
      expect(classifyNotificationType(null), NotificationKind.general);
    });

    test('localizes known type in English and falls back in Polish', () {
      final n = AppNotification(
        id: 'n1',
        category: NotificationCategory.deviceAlarm,
        severity: NotificationSeverity.critical,
        source: 'DEVICE_STATE',
        type: 'boiler.alarm.over_temp',
        title: 'Kocioł: przegrzanie',
        params: const {'deviceName': 'Boiler'},
        firstOccurredAt: DateTime.utc(2026, 12, 21),
        lastOccurredAt: DateTime.utc(2026, 12, 21),
        read: false,
      );
      expect(localizedNotificationTitle(n, isEnglish: false), n.title);
      expect(
        localizedNotificationTitle(n, isEnglish: true),
        'Boiler: boiler over-temperature alarm',
      );
    });
  });

  group('PushRegistrationState', () {
    test('computes system disabled and copies cleanly', () {
      const initial = PushRegistrationState();
      expect(initial.isSystemDisabled, isFalse);
      final denied = initial.copyWith(
        permission: NotificationPermissionStatus.denied,
        lastError: 'err',
      );
      expect(denied.isSystemDisabled, isTrue);
      expect(denied.lastError, 'err');
      expect(denied.copyWith(clearError: true).lastError, isNull);
    });
  });
}
