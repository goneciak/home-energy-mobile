import 'dart:io';

import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_tools/mock_core.dart';
import 'package:test/test.dart';

void main() {
  final root = findRepoRoot(from: Directory.current);
  final fixtures = MockCoreFixtures.load(
    resolveFixturesDir(fixturesRoot(root), readBackendRef(root)),
  );

  late MockCore core;
  late MockCoreServer server;
  late GiCoreClient client;

  setUp(() async {
    core = MockCore(fixtures: fixtures);
    server = await MockCoreServer.start(core: core, port: 0);
    client = GiCoreClient.create(
      address: ApplianceAddress.parse(server.baseUrl),
      vault: InMemoryTokenVault(),
      clientInfo: const ClientInfo(appVersion: '1.0.0', platform: 'test'),
      decodeMode: DecodeMode.strict,
    );
    await client.login(email: 'dev@gihome.test', password: 'pw');
  });

  tearDown(() async {
    await client.close();
    await server.close();
  });

  test(
    'supports push registration, test push, preferences, and overrides',
    () async {
      const installId = '3f6c2b8e-5a1d-4e9b-9c70-2d1f0a7b6c11';
      final reg = await client.registerPushInstallation(
        const RegisterPushRequest(
          appInstallId: installId,
          platform: PushPlatform.android,
          provider: PushProvider.fcm,
          token: 'fcm-token-123456',
        ),
      );
      expect(reg.appInstallId, installId);

      final list = await client.pushInstallations();
      expect(list, hasLength(1));

      final tested = await client.testPushInstallation(installId);
      expect(tested.accepted, isTrue);

      final unread = await client.unreadNotificationsCount();
      expect(unread.unread, 0);

      final prefs = await client.updateNotificationPreferences([
        const NotificationPreferencePatch(
          category: NotificationCategory.deviceAlarm,
          pushEnabled: false,
        ),
      ]);
      expect(
        prefs
            .firstWhere((p) => p.category == NotificationCategory.deviceAlarm)
            .pushEnabled,
        isFalse,
      );

      final overrides = await client.updateNotificationOverrides([
        const NotificationOverrideInput(
          scopeType: NotificationOverrideScope.global,
          pushEnabled: false,
        ),
      ]);
      expect(overrides, hasLength(1));

      await client.removePushInstallation(installId);
      expect(await client.pushInstallations(), isEmpty);
    },
  );

  test('returns 404 HTTP_404 in legacy mode', () async {
    core.mode = MockCoreMode.legacy;
    await expectLater(
      client.unreadNotificationsCount(),
      throwsA(isA<RouteAbsentFailure>()),
    );
  });
}
