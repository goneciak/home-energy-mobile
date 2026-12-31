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
import 'package:gi_home/src/features/appliance/application/connection_router.dart';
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

import '../support/fake_core_adapter.dart';
import '../support/fake_gi_cloud.dart';
import '../support/test_app.dart';

const _link = RemoteLink(
  cloudOrigin: testConsole,
  applianceId: testApplianceId,
);

/// One saved instance with both ways: home network first, GI Cloud when that
/// fails.
void main() {
  late FakeCoreAdapter core;
  late FakeGiCloud cloud;
  late Directory reportRoot;
  const storage = FlutterSecureStorage();

  final profileId = testProfile.profileId;
  final dual = testProfile.linkedRemote(_link, testRemoteOrigin);
  final remoteHost = Uri.parse(testRemoteOrigin).host;

  String coreCredential() => jsonEncode(
    RefreshCredential(
      value: '11111110-1111-4111-8111-111111111111.${'A' * 43}',
      obtainedAt: DateTime.utc(2026, 11, 17),
      absoluteExpiry: DateTime.utc(2099),
    ).toJson(),
  );

  String cloudToken(Duration fromNow) => jsonEncode(
    CloudToken.fromJwt(testCloudJwt(DateTime.now().add(fromNow))).toJson(),
  );

  setUp(() {
    reportRoot = Directory.systemTemp.createTempSync('gi-local-first-');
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
    ApplianceProfile? inactive,
    Duration token = const Duration(hours: 5),
    Set<String> localNames = const {},
  }) async {
    FlutterSecureStorage.setMockInitialValues({
      SecureTokenVault.keyFor(profileId): coreCredential(),
      'p/$profileId/cloud': cloudToken(token),
    });
    tester.platformDispatcher.localesTestValue = const [Locale('pl')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view
      ..physicalSize = const Size(1200, 6400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final saved = profile ?? dual;
    final prefs = (await tester.runAsync(() async {
      final prefs = await inMemoryPreferences();
      await InstanceStore(prefs).write(
        InstanceRegistry(
          instances: [saved, ?inactive],
          activeId: saved.profileId,
        ),
      );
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
          hostResolverProvider.overrideWithValue(
            StaticHostResolver(localNames),
          ),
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

  String location(ProviderContainer container) =>
      container.read(goRouterProvider).state.uri.path;

  List<String> cloudTraffic() => [
    for (final r in cloud.requests)
      if (r.uri.host == remoteHost || r.uri.host == 'console.gi.test')
        '${r.uri}',
  ];

  Future<void> read(WidgetTester tester, ProviderContainer container) async {
    unawaited(
      container
          .read(giCoreClientProvider)!
          .discoverHomes()
          .then<void>((_) {}, onError: (Object _) {}),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
  }

  testWidgets('at home nothing goes to GI Cloud, even with an expired '
      'cloud sign-in', (tester) async {
    final container = await pumpApp(tester, token: const Duration(hours: -1));

    expect(location(container), AppRoutes.home);
    expect(cloudTraffic(), isEmpty);
    expect(find.byKey(const ValueKey('remote-status')), findsNothing);
    await unmount(tester);
  });

  testWidgets('losing the home network moves to GI Cloud without a login or '
      'a restore screen, and back', (tester) async {
    final container = await pumpApp(tester);
    final client = container.read(giCoreClientProvider);
    cloud.lanDown = true;

    await read(tester, container);

    expect(container.read(activeRouteProvider), isA<RouteRelay>());
    expect(location(container), AppRoutes.home);
    expect(container.read(giCoreClientProvider), same(client));
    expect(find.byKey(const ValueKey('remote-status')), findsWidgets);
    expect(core.requestedRoutes, isNot(contains('POST /api/v1/auth/login')));

    cloud.lanDown = false;
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();

    expect(container.read(activeRouteProvider), isA<RouteHome>());
    expect(find.byKey(const ValueKey('remote-status')), findsNothing);
    await unmount(tester);
  });

  testWidgets('a command sent while the home network drops goes out once', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    cloud.lanDown = true;
    final before = cloud.requests.length;

    Object? error;
    unawaited(
      container
          .read(giCoreClientProvider)!
          .markAllNotificationsRead()
          .then<void>((_) {}, onError: (Object e) => error = e),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(error, isA<ApiFailure>());
    final sent = cloud.requests
        .skip(before)
        .where((r) => r.uri.path.endsWith('/notifications/read-all'));
    expect(sent, hasLength(1));
    expect(sent.single.uri.host, isNot(remoteHost));
    await unmount(tester);
  });

  testWidgets('another appliance on the home address gets no credentials', (
    tester,
  ) async {
    final other = FakeCoreAdapter({
      ...mockCoreRoutes(),
      'GET /api/v1/setup/status': (_) => jsonReply({
        ...initializedSetup,
        'initializedAt': '2020-01-01T00:00:00.000Z',
      }),
    });
    cloud.lanStandIn = other;

    final container = await pumpApp(tester);

    expect(location(container), AppRoutes.home);
    expect(container.read(activeRouteProvider), isA<RouteRelay>());
    expect(cloud.lanRequests, isNotEmpty);
    for (final request in cloud.lanRequests) {
      final names = request.headers.keys.map((k) => k.toLowerCase());
      expect(names, isNot(contains('authorization')));
      expect(names, isNot(contains('cookie')));
    }
    await unmount(tester);
  });

  testWidgets('away with an expired cloud sign-in: not forced, offered in the '
      'bar, then connected', (tester) async {
    cloud.lanDown = true;
    final container = await pumpApp(tester, token: const Duration(hours: -1));
    expect(location(container), AppRoutes.restore);
    expect(
      find.textContaining('Nie znaleziono GI Home w sieci Wi-Fi'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('remote-status')));
    await tester.pumpAndSettle();
    expect(location(container), AppRoutes.cloudSignIn);
    await tester.enterText(
      find.byKey(const ValueKey('cloud-email')),
      'owner@gi.test',
    );
    await tester.enterText(
      find.byKey(const ValueKey('cloud-password')),
      testCloudPassword,
    );
    final submit = find.byKey(const ValueKey('cloud-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(location(container), AppRoutes.home);
    expect(container.read(activeRouteProvider), isA<RouteRelay>());
    await unmount(tester);
  });

  for (final away in [false, true]) {
    testWidgets('removing an instance not in use signs it out '
        '${away ? 'through GI Cloud' : 'at home'}', (tester) async {
      final other = testProfile.copyWith(
        profileId: 'f' * 32,
        baseUrl: 'http://192.168.1.77:3000',
        hosts: ['http://192.168.1.77:3000'],
        initializedAt: DateTime.utc(2025),
      );
      cloud.lanDown = away;
      final container = await pumpApp(tester, profile: other, inactive: dual);
      final before = cloud.requests.length;

      unawaited(
        container.read(instanceConnectionManagerProvider).remove(profileId),
      );
      await tester.pumpAndSettle(const Duration(seconds: 1));

      final logout = cloud.requests
          .skip(before)
          .where((r) => r.uri.path.endsWith('/auth/logout'));
      expect(logout.last.uri.host == remoteHost, away);
      expect(
        (await tester.runAsync(storage.readAll))!.keys
            .where((k) => k.startsWith('p/$profileId/')),
        isEmpty,
      );
      await unmount(tester);
    });
  }

  final relayOnly = testProfile.copyWith(
    baseUrl: testRemoteOrigin,
    hosts: [testRemoteOrigin],
    remote: _link,
    remoteUrl: testRemoteOrigin,
  );

  for (final noticeShown in [true, false]) {
    testWidgets('an instance added through GI Cloud '
        '${noticeShown ? 'finds' : 'without the cleartext notice does not '
                  'look for'} its home address', (tester) async {
      final container = await pumpApp(
        tester,
        profile: relayOnly.copyWith(cleartextNoticeShown: noticeShown),
        localNames: {'gi-home.local'},
      );
      await tester.pumpAndSettle(const Duration(seconds: 1));

      final now = container.read(applianceProfileProvider)!;
      expect(now.isRouted, noticeShown);
      expect(
        now.baseUrl,
        noticeShown ? 'http://gi-home.local' : testRemoteOrigin,
      );
      expect(now.remoteUrl, testRemoteOrigin);
      expect(location(container), AppRoutes.home);
      expect(cloud.lanRequests.isEmpty, !noticeShown);
      await unmount(tester);
    });
  }

  testWidgets('connecting through GI Cloud at home saves both ways', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      profile: relayOnly,
      localNames: {'gi-home.local'},
    );
    final probe = (await tester.runAsync(
      () => container
          .read(Provider((ref) => probeFor(ref, relayOnly)))
          .probeAddress(ApplianceAddress.parse(testRemoteOrigin)),
    ))!;

    unawaited(
      container
          .read(instanceConnectionManagerProvider)
          .connectRemote(
            probe,
            _link,
            CloudToken.fromJwt(
              testCloudJwt(DateTime.now().add(const Duration(hours: 24))),
            ),
            cleartextNoticeShown: true,
          ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));

    final saved = container.read(applianceProfileProvider)!;
    expect(saved.isRouted, isTrue);
    expect(saved.baseUrl, 'http://gi-home.local');
    await unmount(tester);
  });

  testWidgets('signed out of GI Cloud at home, Settings offers the sign-in', (
    tester,
  ) async {
    final container = await pumpApp(tester, token: const Duration(hours: -1));
    unawaited(container.read(goRouterProvider).push(AppRoutes.settings));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('settings-cloud-sign-out')), findsNothing);
    final signIn = find.byKey(const ValueKey('settings-cloud-sign-in'));
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();

    expect(location(container), AppRoutes.cloudSignIn);
    await unmount(tester);
  });

  testWidgets('the event stream follows the way', (tester) async {
    final container = await pumpApp(tester);
    expect(container.read(homeStreamKeyProvider), isNotNull);

    cloud.lanDown = true;
    await read(tester, container);

    expect(container.read(homeStreamKeyProvider), isNull);
    await unmount(tester);
  });

  testWidgets('an instance with a home address only sends nothing extra', (
    tester,
  ) async {
    await pumpApp(tester, profile: testProfile);

    expect(cloudTraffic(), isEmpty);
    expect(core.requestedRoutes.take(3), [
      'GET /api/v1/setup/status',
      'POST /api/v1/auth/refresh',
      'GET /api/v1/auth/me',
    ]);
    await unmount(tester);
  });
}
