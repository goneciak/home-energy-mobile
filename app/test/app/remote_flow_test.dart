import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/app/router/app_router.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/connection_ladder.dart';
import 'package:gi_home/src/features/appliance/application/core_client_providers.dart';
import 'package:gi_home/src/features/appliance/application/instance_connection_manager.dart';
import 'package:gi_home/src/features/appliance/data/host_resolver.dart';
import 'package:gi_home/src/features/appliance/data/instance_store.dart';
import 'package:gi_home/src/features/appliance/domain/appliance_profile.dart';
import 'package:gi_home/src/features/appliance/domain/instance_parts.dart';
import 'package:gi_home/src/features/appliance/domain/instance_registry.dart';
import 'package:gi_home/src/features/auth/data/secure_token_vault.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:gi_home/src/features/remote/application/remote_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_core_adapter.dart';
import '../support/fake_gi_cloud.dart';
import '../support/test_app.dart';

const _link = RemoteLink(
  cloudOrigin: testConsole,
  applianceId: testApplianceId,
);

/// Remote access through GI Cloud, with the real providers, session managers,
/// secure storage keys and router.
void main() {
  late FakeCoreAdapter core;
  late FakeGiCloud cloud;
  late SharedPreferencesWithCache prefs;
  late Directory reportRoot;
  const storage = FlutterSecureStorage();

  final profileId = testProfile.profileId;
  final cloudKey = 'p/$profileId/cloud';
  // Reached only through GI Cloud: no address at home is known.
  final remoteProfile = testProfile.copyWith(
    baseUrl: testRemoteOrigin,
    hosts: [testRemoteOrigin],
    remote: _link,
    remoteUrl: testRemoteOrigin,
  );

  String coreCredential() => jsonEncode(
    RefreshCredential(
      value: '11111110-1111-4111-8111-111111111111.${'A' * 43}',
      obtainedAt: DateTime.utc(2026, 11, 17),
      absoluteExpiry: DateTime.utc(2099),
    ).toJson(),
  );

  String cloudToken(Duration fromNow) {
    final expiresAt = DateTime.now().add(fromNow);
    return jsonEncode(CloudToken.fromJwt(testCloudJwt(expiresAt)).toJson());
  }

  setUp(() {
    reportRoot = Directory.systemTemp.createTempSync('gi-remote-');
    addTearDown(() => reportRoot.deleteSync(recursive: true));
    core = FakeCoreAdapter({
      ...mockCoreRoutes(),
      'GET /api/v1/setup/status': (_) => jsonReply(initializedSetup),
    });
    cloud = FakeGiCloud(core);
  });

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    ApplianceProfile? profile,
    Map<String, String> secrets = const {},
  }) async {
    FlutterSecureStorage.setMockInitialValues({...secrets});
    tester.platformDispatcher.localesTestValue = const [Locale('pl')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view
      ..physicalSize = const Size(1200, 6400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    prefs = (await tester.runAsync(() async {
      final prefs = await inMemoryPreferences();
      if (profile != null) {
        await InstanceStore(prefs).write(
          InstanceRegistry(instances: [profile], activeId: profile.profileId),
        );
      }
      return prefs;
    }))!;
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appInfoProvider.overrideWithValue(testAppInfo),
          coreHttpClientAdapterProvider.overrideWithValue(cloud),
          cloudHttpClientAdapterProvider.overrideWithValue(cloud),
          secureStorageProvider.overrideWithValue(storage),
          reportDirectoryProvider.overrideWithValue(() async => reportRoot),
          hostResolverProvider.overrideWithValue(const StaticHostResolver({})),
        ],
        child: const GiHomeApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(GiHomeApp)));
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> cloudSignIn(
    WidgetTester tester, {
    String password = testCloudPassword,
  }) async {
    await tester.enterText(
      find.byKey(const ValueKey('cloud-email')),
      'owner@gi.test',
    );
    await tester.enterText(
      find.byKey(const ValueKey('cloud-password')),
      password,
    );
    await tapKey(tester, 'cloud-submit');
  }

  Future<Map<String, String>> secrets(WidgetTester tester) async =>
      (await tester.runAsync(storage.readAll))!;

  String location(ProviderContainer container) =>
      container.read(goRouterProvider).state.uri.path;

  testWidgets('a new phone connects through GI Cloud, then signs in to GI '
      'Home; the cloud password is kept nowhere', (tester) async {
    final container = await pumpApp(tester);
    await tapKey(tester, 'connect-remote');
    await tester.enterText(
      find.byKey(const ValueKey('cloud-address')),
      'console.gi.test',
    );
    await cloudSignIn(tester);
    expect(container.read(applianceProfileProvider), isNull);

    await tapKey(tester, 'cloud-confirm');

    final profile = container.read(applianceProfileProvider)!;
    expect(profile.remote, _link);
    expect(profile.baseUrl, testRemoteOrigin);
    expect(location(container), AppRoutes.login);
    final stored = await secrets(tester);
    expect(stored.keys, contains('p/${profile.profileId}/cloud'));
    expect(stored.values.join(), isNot(contains(testCloudPassword)));
    expect(stored.values.join(), isNot(contains('gi_remote')));
    final saved = [for (final key in prefs.keys) '${prefs.get(key)}'].join();
    expect(saved, isNot(contains(testCloudPassword)));
    expect(saved, isNot(contains(stored['p/${profile.profileId}/cloud'])));
    await unmount(tester);
  });

  testWidgets('a wrong cloud password and an offline appliance are said '
      'plainly; nothing is saved', (tester) async {
    final container = await pumpApp(tester);
    await tapKey(tester, 'connect-remote');
    await tester.enterText(
      find.byKey(const ValueKey('cloud-address')),
      testConsole,
    );
    await cloudSignIn(tester, password: 'wrong');
    expect(
      find.textContaining('Nieprawidłowy e-mail lub hasło do GI Cloud'),
      findsOneWidget,
    );

    cloud.offline = true;
    await cloudSignIn(tester);

    expect(find.textContaining('nie odpowiada przez GI Cloud'), findsOneWidget);
    expect(container.read(applianceProfileProvider), isNull);
    expect(await secrets(tester), isEmpty);
    await unmount(tester);
  });

  testWidgets('a saved remote instance starts with its stored sessions', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      profile: remoteProfile,
      secrets: {
        SecureTokenVault.keyFor(profileId): coreCredential(),
        cloudKey: cloudToken(const Duration(hours: 5)),
      },
    );

    expect(location(container), AppRoutes.home);
    expect(find.byKey(const ValueKey('remote-status')), findsWidgets);
    await unmount(tester);
  });

  testWidgets('an expired cloud sign-in asks for GI Cloud only, sends '
      'nothing meanwhile and keeps the GI Home session', (tester) async {
    final container = await pumpApp(
      tester,
      profile: remoteProfile,
      secrets: {
        SecureTokenVault.keyFor(profileId): coreCredential(),
        cloudKey: cloudToken(const Duration(hours: -1)),
      },
    );
    expect(location(container), AppRoutes.cloudSignIn);
    expect(cloud.requests, isEmpty);

    await cloudSignIn(tester);

    expect(location(container), AppRoutes.home);
    expect(core.requestedRoutes, contains('POST /api/v1/auth/refresh'));
    expect(core.requestedRoutes, isNot(contains('POST /api/v1/auth/login')));
    await unmount(tester);
  });

  testWidgets('confirming the same remote appliance again keeps the client '
      'in use working', (tester) async {
    final container = await pumpApp(
      tester,
      profile: remoteProfile,
      secrets: {
        SecureTokenVault.keyFor(profileId): coreCredential(),
        cloudKey: cloudToken(const Duration(hours: 5)),
      },
    );
    final client = container.read(giCoreClientProvider)!;
    final session = container.read(activeRemoteSessionProvider);
    final probe = (await tester.runAsync(
      () => container
          .read(Provider((ref) => probeFor(ref, remoteProfile)))
          .probeAddress(ApplianceAddress.parse(testRemoteOrigin)),
    ))!;

    final fresh = CloudToken.fromJwt(
      testCloudJwt(DateTime.now().add(const Duration(hours: 24))),
    );
    await tester.runAsync(
      () => container
          .read(instanceConnectionManagerProvider)
          .connectRemote(probe, _link, fresh),
    );
    await tester.pumpAndSettle();

    expect(container.read(giCoreClientProvider), same(client));
    expect(container.read(activeRemoteSessionProvider), same(session));
    await tester.runAsync(client.discoverHomes);
    await unmount(tester);
  });

  testWidgets('an instance saved in the home network keeps its id and GI '
      'Home session when connected remotely', (tester) async {
    final container = await pumpApp(
      tester,
      profile: testProfile,
      secrets: {SecureTokenVault.keyFor(profileId): coreCredential()},
    );
    unawaited(container.read(goRouterProvider).push(AppRoutes.remoteConnect));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('cloud-address')),
      testConsole,
    );
    await cloudSignIn(tester);
    await tapKey(tester, 'cloud-confirm');

    final profile = container.read(applianceProfileProvider)!;
    expect(profile.profileId, profileId);
    expect(profile.remote, _link);
    // Linking keeps the address at home, which stays the first one tried.
    expect(profile.baseUrl, testProfile.baseUrl);
    expect(profile.remoteUrl, testRemoteOrigin);
    expect(container.read(savedInstancesProvider).instances, hasLength(1));
    expect(location(container), AppRoutes.home);
    expect(core.requestedRoutes, isNot(contains('POST /api/v1/auth/login')));
    await unmount(tester);
  });

  testWidgets('removing a remote instance wipes its cloud token', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      profile: remoteProfile,
      secrets: {
        SecureTokenVault.keyFor(profileId): coreCredential(),
        cloudKey: cloudToken(const Duration(hours: 5)),
      },
    );

    unawaited(
      container.read(instanceConnectionManagerProvider).remove(profileId),
    );
    await tester.pumpAndSettle();

    expect(
      (await secrets(tester)).keys.where((k) => k.startsWith('p/$profileId/')),
      isNot(contains(cloudKey)),
    );
    await unmount(tester);
  });
}
