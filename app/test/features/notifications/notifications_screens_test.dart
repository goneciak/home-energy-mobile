import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/notifications/application/notifications_providers.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';
import 'package:gi_home/src/features/notifications/data/push_messaging_bridge.dart';
import 'package:gi_home/src/features/notifications/presentation/notification_settings_screen.dart';
import 'package:gi_home/src/features/notifications/presentation/notifications_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('NotificationsScreen shows empty state when no notifications', (
    tester,
  ) async {
    await tester.pumpWidget(
      testScreen(
        const NotificationsScreen(),
        overrides: [
          notificationsListProvider.overrideWith(
            _EmptyNotificationsNotifier.new,
          ),
          unreadNotificationsCountProvider.overrideWith(
            _ZeroUnreadNotifier.new,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Brak powiadomień'), findsOneWidget);
  });

  testWidgets(
    'NotificationSettingsScreen shows Firebase not configured notice',
    (tester) async {
      final prefs = await inMemoryPreferences();
      await tester.pumpWidget(
        testScreen(
          const NotificationSettingsScreen(),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            pushMessagingBridgeProvider.overrideWithValue(
              const NoopPushMessagingBridge(),
            ),
            pushInstallationsProvider.overrideWith((ref) async => const []),
            notificationPreferencesProvider.overrideWith(
              _EmptyPrefsNotifier.new,
            ),
            notificationOverridesProvider.overrideWith(
              _EmptyOverridesNotifier.new,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('notif-send-test')), findsOneWidget);
      expect(
        find.textContaining('Brak konfiguracji Firebase w tym buildzie'),
        findsOneWidget,
      );
    },
  );
}

class _EmptyNotificationsNotifier extends NotificationsListNotifier {
  @override
  Future<NotificationsPage?> build() async => const NotificationsPage();
}

class _ZeroUnreadNotifier extends UnreadNotificationsCountNotifier {
  @override
  Future<UnreadNotificationsCount?> build() async =>
      const UnreadNotificationsCount(
        unread: 0,
        unreadCritical: 0,
        unresolvedUnread: 0,
      );
}

class _EmptyPrefsNotifier extends NotificationPreferencesNotifier {
  @override
  Future<List<NotificationPreference>> build() async => const [];
}

class _EmptyOverridesNotifier extends NotificationOverridesNotifier {
  @override
  Future<List<NotificationOverride>> build() async => const [];
}
