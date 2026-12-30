import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/app/router/app_router.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';
import 'package:gi_home/src/features/notifications/domain/notification_deep_link.dart';

import '../../support/fake_core_adapter.dart';
import '../../support/test_app.dart';

class _ColdStartLink extends PendingDeepLinkNotifier {
  @override
  PushDeepLink? build() =>
      const DevicePushDeepLink(homeId: 'home-2', deviceId: 'd2');
}

void main() {
  testWidgets('a cold-start device link waits for the homes and switches', (
    tester,
  ) async {
    Map<String, Object?> home(String id) => {
      'id': id,
      'name': id,
      'role': 'OWNER',
    };
    final core = FakeCoreAdapter({
      ...healthyApplianceRoutes(),
      'POST /api/v1/auth/refresh': (_) => jsonReply(
        {'accessToken': 'access-2', 'expiresIn': 900},
        headers: {
          'set-cookie': [testSetCookie],
        },
      ),
      'GET /api/v1/auth/me': (_) => jsonReply(ownerUser),
      // Answered after the shell is up, as on a killed-app launch.
      'GET /api/v1/homes': (_) => Future.delayed(
        const Duration(milliseconds: 300),
        () => jsonReply([home('home-1'), home('home-2')]),
      ),
      'GET /api/v1/devices': (_) => jsonReply(<Object>[]),
      'GET /api/v1/rooms': (_) => jsonReply(<Object>[]),
    });
    final vault = InMemoryTokenVault(
      RefreshCredential(
        value: '11111111-1111-4111-8111-111111111111.${'B' * 43}',
        obtainedAt: DateTime.utc(2026, 11, 17),
        absoluteExpiry: DateTime.utc(2099),
      ),
    );
    final prefs = await tester.runAsync(
      () => inMemoryPreferences(profile: testProfile),
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs!),
          appInfoProvider.overrideWithValue(testAppInfo),
          coreHttpClientAdapterProvider.overrideWithValue(core),
          tokenVaultProvider.overrideWithValue(vault),
          pendingDeepLinkProvider.overrideWith(_ColdStartLink.new),
        ],
        child: const GiHomeApp(),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GiHomeApp)),
    );

    expect(container.read(homeContextProvider).activeHome?.id, 'home-2');
    expect(
      container.read(goRouterProvider).state.uri.path,
      AppRoutes.device('d2'),
    );
  });
}
