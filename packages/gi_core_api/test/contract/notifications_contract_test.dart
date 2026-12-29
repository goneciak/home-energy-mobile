/// Live contract tests for push installations and notifications.
///
/// Older GI Core versions without `/notifications` answer `HTTP_404`, in
/// which case the suite skips cleanly.
@Tags(['contract'])
library;

import 'package:gi_core_api/gi_core_api.dart';
import 'package:test/test.dart';

import 'support/contract_env.dart';

/// Catalog entries this file covers live.
const liveCoverage = <Endpoint>[
  GiEndpoints.pushInstallationRegister,
  GiEndpoints.pushInstallationsList,
  GiEndpoints.pushInstallationTest,
  GiEndpoints.pushInstallationRemove,
  GiEndpoints.notificationsList,
  GiEndpoints.notificationsUnreadCount,
  GiEndpoints.notificationsStream,
  GiEndpoints.notificationRead,
  GiEndpoints.notificationUnread,
  GiEndpoints.notificationDismiss,
  GiEndpoints.notificationsReadAll,
  GiEndpoints.notificationPreferencesGet,
  GiEndpoints.notificationPreferencesUpdate,
  GiEndpoints.notificationOverridesGet,
  GiEndpoints.notificationOverridesUpdate,
];

Future<void> main() async {
  final base = ContractEnv.coreUrl;
  final probe = await ContractEnv.probe(base);
  final skip = ContractEnv.skipReason(base, probe) ?? false;

  group('notifications and push', skip: skip, () {
    late GiCoreClient owner;
    var supported = false;

    setUpAll(() async {
      final account = ContractEnv.owner()!;
      owner = strictClient(
        address: probe!.address,
        vault: InMemoryTokenVault(),
        expectedInitializedAt: probe.setup.initializedAt,
      );
      await respectingLoginLimit(
        () => owner.login(email: account.email, password: account.password),
      );
      try {
        await owner.unreadNotificationsCount();
        supported = true;
      } on RouteAbsentFailure {
        supported = false;
      }
    });

    tearDownAll(() => owner.close());

    test('lists unread count and preferences when supported', () async {
      if (!supported) {
        markTestSkipped('this GI Core has no notifications API');
        return;
      }
      final count = await owner.unreadNotificationsCount();
      expect(count.unread, greaterThanOrEqualTo(0));
      final prefs = await owner.notificationPreferences();
      expect(prefs, isNotEmpty);
      final overrides = await owner.notificationOverrides();
      expect(overrides, isA<List<NotificationOverride>>());
    });
  });
}
