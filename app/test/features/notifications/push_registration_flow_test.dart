import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/appliance/application/instance_connection_manager.dart';
import 'package:gi_home/src/features/appliance/data/instance_store.dart';
import 'package:gi_home/src/features/appliance/domain/instance_registry.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/auth/data/secure_token_vault.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/notifications/application/push_providers.dart';
import 'package:gi_home/src/features/notifications/data/push_install_store.dart';
import 'package:gi_home/src/features/notifications/data/push_messaging_bridge.dart';
import 'package:gi_home/src/features/notifications/domain/push_registration_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fake_core_adapter.dart';
import '../../support/test_app.dart';

class _Storage extends Mock implements FlutterSecureStorage;

final class _FakeBridge implements PushMessagingBridge {
  NotificationPermissionStatus permission =
      NotificationPermissionStatus.granted;
  int generation = 1;
  int deletions = 0;
  bool offline = false;

  String get token => 'fcm-$generation';

  @override
  PushBridgeStatus get status => PushBridgeStatus.ready;
  @override
  PushPlatform get platform => PushPlatform.android;
  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
  @override
  Stream<PushMessage> get onForegroundMessage => const Stream.empty();
  @override
  Stream<PushMessage> get onMessageOpenedApp => const Stream.empty();
  @override
  Stream<String> get onDeepLink => const Stream.empty();
  @override
  Future<PushBridgeStatus> initialize() async => status;
  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async =>
      permission;
  @override
  Future<NotificationPermissionStatus> requestPermission() async => permission;
  @override
  Future<String?> getToken() async => token;
  @override
  Future<bool> deleteToken() async {
    if (offline) return false;
    deletions++;
    generation++;
    return true;
  }

  @override
  Future<PushMessage?> getInitialMessage() async => null;
  @override
  Future<String?> takeInitialDeepLink() async => null;
  @override
  Future<bool> openNotificationSettings() async => false;
  @override
  Future<void> setBadgeCount(int count) async {}
  @override
  Future<void> ensureAndroidChannels({
    required String infoName,
    required String infoDesc,
    required String warningName,
    required String warningDesc,
    required String criticalName,
    required String criticalDesc,
  }) async {}
}

const _otherId = 'fedcba9876543210fedcba9876543210';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCoreAdapter core;
  late _FakeBridge bridge;
  late Map<String, String> secrets;
  late List<String> registered;
  late int removals;
  late List<String> events;
  late bool offline;
  late bool invalidated;

  Map<String, Object?> installation(RequestOptions request) => {
    'id': 'inst-1',
    'appInstallId': (request.data as Map?)?['appInstallId'] ?? 'x',
    'platform': 'ANDROID',
    'provider': 'FCM',
    'lastSeenAt': '2026-11-20T10:00:00.000Z',
    'invalidated': false,
  };

  setUp(() {
    bridge = _FakeBridge();
    secrets = {};
    registered = [];
    removals = 0;
    events = [];
    offline = false;
    invalidated = false;
    core = FakeCoreAdapter({
      ...healthyApplianceRoutes(),
      'POST /api/v1/auth/login': (_) => jsonReply(
        {'accessToken': 'access', 'expiresIn': 900, 'user': ownerUser},
        headers: {
          'set-cookie': [testSetCookie],
        },
      ),
      'GET /api/v1/auth/me': (_) => jsonReply(ownerUser),
      'POST /api/v1/auth/logout': (_) => jsonReply(null, status: 204),
      'POST /api/v1/push/installations': (request) {
        registered.add((request.data as Map)['token'] as String);
        events.add('POST');
        return jsonReply(installation(request), status: 201);
      },
      'GET /api/v1/push/installations': (request) => jsonReply([
        {
          ...installation(request),
          'appInstallId': 'install-id-1',
          'invalidated': invalidated,
        },
      ]),
      'DELETE /api/v1/push/installations/install-id-1': (request) {
        if (offline) {
          throw DioException.connectionError(
            requestOptions: request,
            reason: 'offline',
          );
        }
        removals++;
        events.add('DELETE');
        return jsonReply(null, status: 204);
      },
    });
  });

  Future<ProviderContainer> signedIn({bool secondInstance = false}) async {
    final prefs = await inMemoryPreferences(profile: testProfile);
    await prefs.setString(PushInstallStore.appInstallIdKey, 'install-id-1');
    if (secondInstance) {
      await InstanceStore(prefs).write(
        InstanceRegistry(
          instances: [
            testProfile,
            testProfile.copyWith(
              profileId: _otherId,
              baseUrl: 'http://192.168.1.30',
              hosts: ['http://192.168.1.30'],
            ),
          ],
        ),
      );
      secrets[SecureTokenVault.keyFor(_otherId)] = jsonEncode(
        RefreshCredential(
          value: '11111111-1111-4111-8111-111111111111.${'B' * 43}',
          obtainedAt: DateTime.utc(2026, 11, 17),
          absoluteExpiry: DateTime.utc(2099),
        ).toJson(),
      );
    }
    final storage = _Storage();
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((i) async => secrets[i.namedArguments[#key]]);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((i) async {
      secrets[i.namedArguments[#key] as String] =
          i.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: any(named: 'key')))
        .thenAnswer((i) async => secrets.remove(i.namedArguments[#key]));
    when(storage.readAll).thenAnswer((_) async => {...secrets});

    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appInfoProvider.overrideWithValue(testAppInfo),
        coreHttpClientAdapterProvider.overrideWithValue(core),
        secureStorageProvider.overrideWithValue(storage),
        pushMessagingBridgeProvider.overrideWithValue(bridge),
        appForegroundProvider.overrideWithValue(AppForeground()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(authSessionProvider, (_, _) {});
    await container.read(authSessionProvider.future);
    await container
        .read(authSessionProvider.notifier)
        .login(email: 'owner@gihome.test', password: 'Secret123');
    return container;
  }

  PushLifecycleNotifier push(ProviderContainer container) =>
      container.read(pushLifecycleProvider.notifier);

  test('a token is obtained and registered', () async {
    final container = await signedIn();
    await push(container).syncNow();
    expect(registered, ['fcm-1']);
    expect(
      container.read(pushLifecycleProvider).syncStatus,
      PushSyncStatus.registered,
    );
  });

  test('a sync asked for while one runs is run afterwards', () async {
    final container = await signedIn();
    final first = push(container).syncNow();
    final second = push(container).syncNow();
    await Future.wait([first, second]);
    expect(registered, hasLength(2));
  });

  test('a rejected token is deleted before the new registration', () async {
    final container = await signedIn();
    await push(container).syncNow();
    await push(container).reregisterFreshToken();
    expect(registered, ['fcm-1', 'fcm-2']);
  });

  test('an invalidated current token is rotated on any sync', () async {
    final container = await signedIn();
    await push(container).syncNow();
    invalidated = true;
    await push(container).syncNow();
    expect(registered, ['fcm-1', 'fcm-2']);
  });

  test('an invalidation of an already replaced token keeps it', () async {
    invalidated = true;
    final container = await signedIn();
    await push(container).syncNow();
    expect(bridge.deletions, 0);
    expect(registered, ['fcm-1']);
  });

  test(
    'logout deletes the token when no other instance is signed in',
    () async {
      final container = await signedIn();
      await container.read(authSessionProvider.notifier).logout();
      expect(removals, 1);
      expect(bridge.deletions, 1);
    },
  );

  test('logout keeps the token another signed-in instance uses', () async {
    final container = await signedIn(secondInstance: true);
    await container.read(authSessionProvider.notifier).logout();
    expect(removals, 1);
    expect(bridge.deletions, 0);
  });

  test('removing the instance keeps the token others use', () async {
    final container = await signedIn(secondInstance: true);
    await container
        .read(instanceConnectionManagerProvider)
        .remove(testProfile.profileId);
    expect(removals, 1);
    expect(bridge.deletions, 0);
  });

  test('turning push off for this phone deletes the token', () async {
    final container = await signedIn(secondInstance: true);
    await push(container).setEnabledForThisPhone(false);
    expect(bridge.deletions, 1);
  });

  test('an offline logout deletes the token at the next start', () async {
    final container = await signedIn();
    await push(container).syncNow();
    offline = true;
    bridge.offline = true;
    await container.read(authSessionProvider.notifier).logout();
    expect(bridge.deletions, 0);

    bridge.offline = false;
    await push(container).syncNow();
    expect(bridge.deletions, 1);
    await push(container).syncNow();
    expect(bridge.deletions, 1);
  });

  test('a restart retries a pending token deletion while signed out', () async {
    final prefs = await inMemoryPreferences();
    await prefs.setBool(PushInstallStore.tokenDeletionPendingKey, true);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        pushMessagingBridgeProvider.overrideWithValue(bridge),
        appForegroundProvider.overrideWithValue(AppForeground()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authSessionProvider.future);
    await pumpEventQueue();
    expect(bridge.deletions, 1);
    expect(prefs.getBool(PushInstallStore.tokenDeletionPendingKey), isFalse);
  });

  test('a revoked permission unregisters after a restart', () async {
    bridge.permission = NotificationPermissionStatus.denied;
    final container = await signedIn();
    await push(container).syncNow();
    expect(removals, 1);
    expect(registered, isEmpty);
    expect(bridge.deletions, 0);
  });

  test('demo mode touches neither the real token nor the setting', () async {
    final container = await signedIn();
    await push(container).syncNow();
    await container.read(demoModeProvider.notifier).enter();
    await push(container).setEnabledForThisPhone(false);
    await push(container).unregisterCurrentDevice(deleteLocalToken: true);
    expect(bridge.deletions, 0);
    expect(removals, 0);
    container.read(demoModeProvider.notifier).exit();
    expect(container.read(pushInstallStoreProvider).disabledByUser, isFalse);
  });

  test('removing an inactive instance removes its installation', () async {
    final container = await signedIn(secondInstance: true);
    core.routes['POST /api/v1/auth/refresh'] = (_) => jsonReply(
      {'accessToken': 'access-2', 'expiresIn': 900},
      headers: {
        'set-cookie': [testSetCookie],
      },
    );
    await push(container).syncNow();
    await container.read(instanceConnectionManagerProvider).remove(_otherId);
    expect(removals, 1);
    expect(bridge.deletions, 0);
  });

  test('a sync during logout registers nothing', () async {
    final container = await signedIn();
    await push(container).syncNow();
    final running = push(container).syncNow();
    final logout = container.read(authSessionProvider.notifier).logout();
    final during = push(container).syncNow();
    await Future.wait([running, logout, during]);
    expect(events.last, 'DELETE');
  });

  test('a session ended by the server deletes the token', () async {
    final container = await signedIn();
    await push(container).syncNow();
    core.routes['POST /api/v1/auth/refresh'] = (_) => jsonReply({
      'statusCode': 401,
      'code': 'AUTH_SESSION_REVOKED',
      'message': 'revoked',
    }, status: 401);
    core.routes['GET /api/v1/auth/me'] = (_) => jsonReply({
      'statusCode': 401,
      'code': 'AUTH_UNAUTHORIZED',
      'message': 'expired',
    }, status: 401);
    final client = container.read(giCoreClientProvider)!;
    await expectLater(client.me(), throwsA(isA<ApiFailure>()));
    await pumpEventQueue();
    expect(bridge.deletions, 1);
  });

  test('a failed logout of all sessions keeps push working', () async {
    final container = await signedIn();
    await push(container).syncNow();
    core.routes['POST /api/v1/auth/logout-all'] = (_) => jsonReply({
      'statusCode': 500,
      'code': 'INTERNAL_ERROR',
      'message': 'boom',
    }, status: 500);
    registered.clear();
    await expectLater(
      container.read(authSessionProvider.notifier).logoutAll(),
      throwsA(isA<ApiFailure>()),
    );
    await push(container).syncNow();
    await pumpEventQueue();
    expect(registered, isNotEmpty);
    expect(events.last, 'POST');
  });
}
