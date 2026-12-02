import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/app/router/app_router.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/appliance/application/connection_ladder.dart';
import 'package:gi_home/src/features/appliance/application/instance_connection_manager.dart';
import 'package:gi_home/src/features/appliance/data/host_resolver.dart';
import 'package:gi_home/src/features/appliance/data/instance_store.dart';
import 'package:gi_home/src/features/appliance/domain/instance_registry.dart';
import 'package:gi_home/src/features/auth/data/secure_token_vault.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/data/home_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../support/accessibility.dart';
import '../support/fake_core_adapter.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage;

const _idB = 'fedcba9876543210fedcba9876543210';
const _idC = 'cccccccccccccccccccccccccccccccc';
const _hostA = '10.0.2.2';
const _hostB = '192.168.1.30';
const _hostC = '192.168.1.40';
const _homeB = 'bbbbbbbb-0000-4000-8000-000000000002';

/// One in-process GI Core: its own fingerprint, tokens and devices.
final class _Core {
  new(this.letter, this.initializedAt, {this.homes});

  final String letter;
  DateTime? initializedAt;

  /// `null` is an older GI Core, without homes.
  final List<Map<String, Object?>>? homes;
  int rotations = 0;

  /// Holds back refresh answers until completed.
  Completer<void>? holdRefresh;

  /// Every refresh token this Core received.
  final received = <String>[];

  String token(int rotation) =>
      '1111111$rotation-1111-4111-8111-111111111111.${letter * 43}';
}

/// Several saved GI Home instances through the real providers, session
/// manager, vaults and router.
void main() {
  late FakeCoreAdapter core;
  late Map<String, _Core> cores;
  late Map<String, String> secrets;
  late MockSecureStorage storage;
  late Directory reportRoot;

  final profileB = testProfile.copyWith(
    profileId: _idB,
    label: 'Domek',
    baseUrl: 'http://$_hostB',
    hosts: ['http://$_hostB'],
    initializedAt: DateTime.utc(2026, 3, 1, 8),
  );
  final profileC = testProfile.copyWith(
    profileId: _idC,
    label: 'Garaż',
    baseUrl: 'http://$_hostC',
    hosts: ['http://$_hostC'],
    initializedAt: DateTime.utc(2026, 4, 1, 8),
  );

  String storedToken(String profileId) =>
      (jsonDecode(secrets[SecureTokenVault.keyFor(profileId)]!)
              as Map<String, Object?>)['value']!
          as String;

  Set<String> keysOf(String profileId) => {
    for (final key in secrets.keys)
      if (key.startsWith('p/$profileId/')) key,
  };

  setUp(() {
    reportRoot = Directory.systemTemp.createTempSync('gi-instances-');
    addTearDown(() => reportRoot.deleteSync(recursive: true));
    secrets = {};
    storage = MockSecureStorage();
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

    cores = {
      _hostA: _Core('A', testProfile.initializedAt),
      _hostB: _Core(
        'B',
        profileB.initializedAt,
        homes: [
          {'id': _homeB, 'name': 'Dom B', 'role': 'OWNER'},
        ],
      ),
      _hostC: _Core('C', profileC.initializedAt),
    };
    for (final (id, host) in [
      (testProfile.profileId, _hostA),
      (_idB, _hostB),
      (_idC, _hostC),
    ]) {
      secrets[SecureTokenVault.keyFor(id)] = jsonEncode(
        RefreshCredential(
          value: cores[host]!.token(0),
          obtainedAt: DateTime.utc(2026, 11, 17),
          absoluteExpiry: DateTime.utc(2099),
        ).toJson(),
      );
    }

    _Core of(RequestOptions request) => cores[request.uri.host]!;
    core = FakeCoreAdapter({
      'GET /api/v1/health/live': (_) => jsonReply({'status': 'ok'}),
      'GET /api/v1/setup/status': (request) {
        final at = of(request).initializedAt;
        return jsonReply(
          at == null
              ? uninitializedSetup
              : {...initializedSetup, 'initializedAt': at.toIso8601String()},
        );
      },
      'POST /api/v1/auth/refresh': (request) async {
        final c = of(request);
        c.received.add(
          (request.data as Map<String, Object?>)['refreshToken']! as String,
        );
        final rotation = ++c.rotations;
        await c.holdRefresh?.future;
        return jsonReply({
          'accessToken': 'access-${c.letter}-$rotation',
          'expiresIn': 900,
          'refreshToken': c.token(rotation),
          'refreshExpiresIn': 2000000,
        });
      },
      'GET /api/v1/auth/me': (_) => jsonReply(ownerUser),
      'POST /api/v1/auth/logout': (_) => jsonReply(null, status: 204),
      'GET /api/v1/homes': (request) => of(request).homes == null
          ? jsonReply(errorEnvelope(404, 'HTTP_404'), status: 404)
          : jsonReply(of(request).homes),
      'GET /api/v1/devices': (request) => jsonReply({
        'items': [
          {
            ...fixtureDeviceJson(),
            'name': 'Piec ${of(request).letter}',
            'homeId': ?(of(request).homes == null ? null : _homeB),
            'roomId': null,
          },
        ],
        'page': 1,
        'total': 1,
        'totalPages': 1,
        'limit': 100,
      }),
      'GET /api/v1/rooms': (_) => jsonReply(<Object?>[]),
    });
  });

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    bool settle = true,
  }) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pl')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view
      ..physicalSize = const Size(1200, 6400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final prefs = await tester.runAsync(() async {
      final prefs = await inMemoryPreferences();
      await InstanceStore(
        prefs,
      ).write(InstanceRegistry(instances: [testProfile, profileB, profileC]));
      return prefs;
    });
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs!),
          appInfoProvider.overrideWithValue(testAppInfo),
          coreHttpClientAdapterProvider.overrideWithValue(core),
          secureStorageProvider.overrideWithValue(storage),
          reportDirectoryProvider.overrideWithValue(() async => reportRoot),
          hostResolverProvider.overrideWithValue(const StaticHostResolver({})),
        ],
        child: const GiHomeApp(),
      ),
    );
    // A held restore shows a spinner that never settles.
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(seconds: 1));
    }
    return ProviderScope.containerOf(tester.element(find.byType(GiHomeApp)));
  }

  Future<void> switchTo(
    WidgetTester tester,
    ProviderContainer container,
    String profileId,
  ) async {
    unawaited(container.read(goRouterProvider).push(AppRoutes.instances));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('instance-$profileId')));
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  }

  /// No Core ever saw another one's token, and none saw one twice.
  void expectNoCrossedTokens() {
    for (final c in cores.values) {
      expect(c.received.every((t) => t.endsWith(c.letter * 43)), isTrue);
      expect(c.received.toSet(), hasLength(c.received.length));
    }
  }

  testWidgets('switching restores each stored session without a login, keeps '
      'tokens, snapshots and homes apart, with and without homes', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    expect(find.text('Piec A'), findsWidgets);
    // Only the instance in use is talked to.
    expect(cores[_hostB]!.received, isEmpty);
    expect(cores[_hostC]!.received, isEmpty);

    await switchTo(tester, container, _idB);

    expect(find.text('Piec B'), findsWidgets);
    expect(find.text('Piec A'), findsNothing);
    expect(find.byKey(const ValueKey('active-home')), findsOneWidget);
    expect(storedToken(_idB), cores[_hostB]!.token(1));
    expect(storedToken(testProfile.profileId), cores[_hostA]!.token(1));
    expect(storedToken(_idC), cores[_hostC]!.token(0));
    expect(
      keysOf(_idB).where((k) => k.startsWith(ScopeKey.snapshotsOf(_idB))),
      isNotEmpty,
    );
    final homes = container.read(instanceStoreProvider);
    expect(homes.read().activeId, _idB);

    await switchTo(tester, container, testProfile.profileId);

    expect(find.text('Piec A'), findsWidgets);
    expect(find.text('Piec B'), findsNothing);
    expect(find.byKey(const ValueKey('active-home')), findsNothing);
    expect(cores[_hostA]!.received, hasLength(1));
    expectNoCrossedTokens();
    // The older Core is never sent a home of the newer one.
    expect(
      core.requests.where(
        (r) =>
            r.uri.host == _hostA && r.uri.queryParameters.containsKey('homeId'),
      ),
      isEmpty,
    );
    expect(
      container
          .read(diagnosticsServiceProvider)
          .httpLog
          .map((e) => e.message)
          .join(),
      isNot(contains(_hostB)),
    );
    await unmount(tester);
  });

  testWidgets('switching away and back during a refresh: the rotated token '
      'is stored for its own instance and never sent twice', (tester) async {
    final a = cores[_hostA]!..holdRefresh = Completer<void>();
    final container = await pumpApp(tester, settle: false);
    expect(a.received, [a.token(0)]);
    final manager = container.read(instanceConnectionManagerProvider);

    await manager.switchTo(_idB);
    await tester.pump(const Duration(seconds: 1));
    await manager.switchTo(testProfile.profileId);
    await tester.pump(const Duration(seconds: 1));
    // The new client of A waits for the running refresh.
    expect(a.received, [a.token(0)]);

    a.holdRefresh!.complete();
    await tester.pumpAndSettle();

    expect(storedToken(testProfile.profileId), startsWith('1111111'));
    expect(storedToken(testProfile.profileId), endsWith('A' * 43));
    expect(storedToken(_idB), endsWith('B' * 43));
    expect(find.text('Piec A'), findsWidgets);
    expectNoCrossedTokens();
    await unmount(tester);
  });

  for (final delay in [16, 48, 120, 250]) {
    testWidgets('a restore answering during the page transition (${delay}ms)', (
      tester,
    ) async {
      final container = await pumpApp(tester);
      final b = cores[_hostB]!..holdRefresh = Completer<void>();

      await container.read(instanceConnectionManagerProvider).switchTo(_idB);
      for (var elapsed = 0; elapsed < delay; elapsed += 16) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      b.holdRefresh!.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Piec B'), findsWidgets);
      await unmount(tester);
    });
  }

  testWidgets('a command in flight blocks switching and removing the one in '
      'use', (tester) async {
    final container = await pumpApp(tester);
    final release = container.read(commandGuardProvider.notifier).hold();
    final manager = container.read(instanceConnectionManagerProvider);

    await switchTo(tester, container, _idB);

    expect(
      container.read(applianceProfileProvider)!.profileId,
      testProfile.profileId,
    );
    expect(find.text('Poczekaj na zakończenie polecenia.'), findsOneWidget);
    expect(await manager.remove(testProfile.profileId), isFalse);
    expect(keysOf(testProfile.profileId), isNotEmpty);
    release();
    await unmount(tester);
  });

  testWidgets('removing an instance not in use signs it out on its own '
      'address and wipes only its data', (tester) async {
    final container = await pumpApp(tester);
    await switchTo(tester, container, _idB);
    await switchTo(tester, container, testProfile.profileId);
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getString(DeviceHomeStore.key), contains(_idB));
    final kept = keysOf(testProfile.profileId);
    core.requests.clear();

    final removed = container
        .read(instanceConnectionManagerProvider)
        .remove(_idB);
    await tester.pumpAndSettle();

    expect(await removed, isTrue);
    expect(
      core.requests
          .where((r) => r.uri.path.endsWith('/auth/logout'))
          .map((r) => r.uri.host),
      [_hostB],
    );
    expect(keysOf(_idB), isEmpty);
    expect(prefs.getString(DeviceHomeStore.key), isNot(contains(_idB)));
    expect(keysOf(testProfile.profileId), kept);
    expect(storedToken(_idC), cores[_hostC]!.token(0));
    expect(
      container.read(savedInstancesProvider).instances.map((i) => i.profileId),
      [testProfile.profileId, _idC],
    );
    expect(find.text('Piec A'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('another appliance on the address of a removed instance gets '
      'no credential', (tester) async {
    final container = await pumpApp(tester);
    cores[_hostB]!.initializedAt = DateTime.utc(2026, 6);
    core.requests.clear();

    final removed = container
        .read(instanceConnectionManagerProvider)
        .remove(_idB);
    await tester.pumpAndSettle();

    expect(await removed, isTrue);
    expect(
      core.requests.where((r) => r.uri.host == _hostB).map((r) => r.uri.path),
      ['/api/v1/setup/status'],
    );
    expect(keysOf(_idB), isEmpty);
    await unmount(tester);
  });

  testWidgets('removing the one in use moves to the next with its session', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    unawaited(container.read(goRouterProvider).push(AppRoutes.instances));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('instance-menu-${testProfile.profileId}')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usuń z telefonu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Usuń z telefonu'));
    await tester.pumpAndSettle();

    expect(find.text('Piec B'), findsWidgets);
    expect(keysOf(testProfile.profileId), isEmpty);
    expect(storedToken(_idC), cores[_hostC]!.token(0));
    expectNoCrossedTokens();
    await unmount(tester);
  });

  testWidgets('a reset appliance loses only its own session', (tester) async {
    final container = await pumpApp(tester);
    cores[_hostB]!.initializedAt = null;

    await switchTo(tester, container, _idB);

    expect(find.text('Dokończ konfigurację'), findsOneWidget);
    expect(keysOf(_idB), isEmpty);
    expect(cores[_hostB]!.received, isEmpty);
    expect(storedToken(_idC), cores[_hostC]!.token(0));
    final saved = container.read(savedInstancesProvider);
    expect(saved.byId(_idB)!.isInitialized, isFalse);
    expect(saved.byId(testProfile.profileId)!.isInitialized, isTrue);

    // The list stays reachable, and leads back.
    await tester.tap(find.text('Moje GI Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('instance-${testProfile.profileId}')));
    await tester.pumpAndSettle();
    expect(find.text('Piec A'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('a setup check never gives one instance the fingerprint of '
      'another saved one', (tester) async {
    final container = await pumpApp(tester);
    cores[_hostB]!.initializedAt = null;
    await switchTo(tester, container, _idB);
    expect(find.text('Dokończ konfigurację'), findsOneWidget);

    // The address of B now leads to the appliance saved as C.
    cores[_hostB]!.initializedAt = profileC.initializedAt;
    await tester.tap(find.text('Sprawdź ponownie'));
    await tester.pumpAndSettle();

    expect(find.text('Dokończ konfigurację'), findsOneWidget);
    final saved = container.read(savedInstancesProvider);
    expect(saved.byId(_idB)!.isInitialized, isFalse);
    expect(cores[_hostB]!.received, isEmpty);
    await unmount(tester);
  });

  testWidgets('confirming a saved appliance at a new address moves it '
      'instead of adding one', (tester) async {
    final container = await pumpApp(tester);
    final manager = container.read(instanceConnectionManagerProvider);
    final probe = ProbeResult(
      address: ApplianceAddress.parse('192.168.1.99'),
      health: HealthLive.fromJson({'status': 'ok'}),
      setup: SetupStatus.fromJson({
        ...initializedSetup,
        'initializedAt': profileC.initializedAt!.toIso8601String(),
      }),
    );
    cores['192.168.1.99'] = cores[_hostC]!;

    final connected = manager.connect(probe);
    await tester.pumpAndSettle();

    expect(await connected, isTrue);
    final saved = container.read(savedInstancesProvider);
    expect(saved.instances, hasLength(3));
    expect(saved.activeId, _idC);
    expect(saved.active!.baseUrl, 'http://192.168.1.99');
    expect(saved.byId(testProfile.profileId)!.baseUrl, testProfile.baseUrl);
    expect(find.text('Piec C'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('renaming is kept on the phone and the list is accessible', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final container = await pumpApp(tester);
    unawaited(container.read(goRouterProvider).push(AppRoutes.instances));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('instance-menu-$_idB')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zmień nazwę'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Działka');
    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();

    expect(find.text('Działka'), findsOneWidget);
    expect(find.byTooltip('Opcje: Działka'), findsOneWidget);
    final saved = container.read(instanceStoreProvider).read().byId(_idB)!;
    expect(saved.displayName, 'Działka');
    expect(saved.label, 'Domek');
    expect(
      tester.getSemantics(
        find.byKey(ValueKey('instance-${testProfile.profileId}')),
      ),
      isSemantics(isSelected: true),
    );
    await expectAccessibilityGuidelines(tester);
    semantics.dispose();
    await unmount(tester);
  });
}
