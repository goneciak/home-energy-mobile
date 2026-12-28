import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';
import 'package:gi_home/src/features/notifications/data/push_install_store.dart';
import 'package:gi_home/src/features/notifications/data/push_messaging_bridge.dart';
import 'package:gi_home/src/features/notifications/domain/notification_deep_link.dart';
import 'package:gi_home/src/features/notifications/domain/push_registration_state.dart';

import '../../support/test_app.dart';

void main() {
  test('PushInstallStore persists a stable UUID v4 install id', () async {
    final prefs = await inMemoryPreferences();
    final store = PushInstallStore(prefs);
    final first = await store.getOrCreateInstallId();
    final second = await store.getOrCreateInstallId();
    expect(first, equals(second));
    expect(first.length, greaterThanOrEqualTo(32));
  });

  test('pendingDeepLinkProvider stores and clears a deep link', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    const link = DevicePushDeepLink(homeId: 'h1', deviceId: 'd1');
    container.read(pendingDeepLinkProvider.notifier).set(link);
    expect(container.read(pendingDeepLinkProvider), equals(link));
    expect(
      container.read(pendingDeepLinkProvider.notifier).take(),
      equals(link),
    );
    expect(container.read(pendingDeepLinkProvider), isNull);
  });

  test(
    'PushLifecycleNotifier records notConfigured when Firebase is absent',
    () async {
      final prefs = await inMemoryPreferences();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appForegroundProvider.overrideWithValue(AppForeground()),
          pushMessagingBridgeProvider.overrideWithValue(
            const NoopPushMessagingBridge(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(pushLifecycleProvider.notifier).ensureInitialized();
      final state = container.read(pushLifecycleProvider);
      expect(state.bridgeStatus, PushBridgeStatus.notConfigured);
      expect(state.appInstallId, isNotNull);
    },
  );
}
