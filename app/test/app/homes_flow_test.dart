import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/app/router/app_router.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/data/scope_key.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/core/widgets/state_views.dart';
import 'package:gi_home/src/features/appliance/application/appliance_profile_notifier.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';
import 'package:gi_home/src/features/devices/application/device_snapshot.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../support/accessibility.dart';
import '../support/fake_core_adapter.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

class MockSecureStorage extends Mock implements FlutterSecureStorage;

const homeA = 'aaaaaaaa-0000-4000-8000-000000000001';
const homeB = 'bbbbbbbb-0000-4000-8000-000000000002';
const deviceA = 'aaaaaaaa-1111-4111-8111-000000000001';
const deviceB = 'bbbbbbbb-1111-4111-8111-000000000002';

/// Homes through the real providers, session manager and router: selection,
/// switching, revocation and what is kept for each home and account.
void main() {
  late FakeCoreAdapter core;
  late Map<String, String> secrets;
  late MockSecureStorage storage;
  late Directory reportRoot;

  /// What `GET /homes` answers; `null` is an older GI Core.
  late List<Map<String, Object?>>? homes;
  late Map<String, Object?> user;

  /// Holds back the device list of a home until completed.
  late Map<String, Completer<void>> held;

  Map<String, Object?> home(String id, String name, [String role = 'OWNER']) =>
      {'id': id, 'name': name, 'role': role};

  Map<String, Object?> device(String id, String name, String? homeId) => {
    ...fixtureDeviceJson(),
    'id': id,
    'name': name,
    'homeId': ?homeId,
    'roomId': null,
  };

  Map<String, Object?> page(List<Map<String, Object?>> items) => {
    'items': items,
    'page': 1,
    'total': items.length,
    'totalPages': 1,
    'limit': 100,
  };

  setUp(() {
    reportRoot = Directory.systemTemp.createTempSync('gi-homes-');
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
    homes = [home(homeA, 'Dom A'), home(homeB, 'Dom B', 'VIEWER')];
    user = ownerUser;
    held = {};
    core = FakeCoreAdapter({
      ...healthyApplianceRoutes(),
      'POST /api/v1/auth/login': (_) => jsonReply(
        {'accessToken': 'access-1', 'expiresIn': 900, 'user': user},
        headers: {
          'set-cookie': [testSetCookie],
        },
      ),
      'GET /api/v1/auth/me': (_) => jsonReply(user),
      'POST /api/v1/auth/logout': (_) => jsonReply(null, status: 204),
      'GET /api/v1/homes': (_) => homes == null
          ? jsonReply(errorEnvelope(404, 'HTTP_404'), status: 404)
          : jsonReply(homes),
      'GET /api/v1/devices': (request) async {
        final id = request.uri.queryParameters['homeId'];
        await held[id]?.future;
        return jsonReply(
          page(switch (id) {
            homeA => [device(deviceA, 'Piec domu A', homeA)],
            homeB => [device(deviceB, 'Piec domu B', homeB)],
            _ => [device(deviceA, 'Piec', null)],
          }),
        );
      },
      'GET /api/v1/rooms': (_) => jsonReply(<Object?>[]),
    });
  });

  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pl')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view
      ..physicalSize = const Size(1200, 6400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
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
          secureStorageProvider.overrideWithValue(storage),
          reportDirectoryProvider.overrideWithValue(() async => reportRoot),
        ],
        child: const GiHomeApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(GiHomeApp)));
  }

  Future<void> logIn(WidgetTester tester) async {
    await tester.enterText(
      find.byType(TextFormField).first,
      'owner@gihome.test',
    );
    await tester.enterText(find.byType(TextFormField).last, 'Secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Zaloguj'));
    await tester.pumpAndSettle();
  }

  Finder key(String value) => find.byKey(ValueKey(value));

  Future<void> tapKey(WidgetTester tester, String value) async {
    await tester.tap(key(value));
    await tester.pumpAndSettle();
  }

  /// The `homeId` of every request of [path] so far.
  List<String?> homeIdsOf(String path) => [
    for (final request in core.requests)
      if (request.method == 'GET' && request.uri.path == path)
        request.uri.queryParameters['homeId'],
  ];

  Set<String> snapshotKeys() => {
    for (final key in secrets.keys)
      if (key.startsWith(ScopeKey.snapshotsOf(testProfile.profileId))) key,
  };

  String snapshotKey(String? home, {Map<String, Object?>? of}) => ScopeKey(
    instance: testProfile.profileId,
    user: (of ?? ownerUser)['id']! as String,
    home: home,
  ).snapshotKey;

  /// Polling timers end with the app.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  }

  testWidgets(
    'an older GI Core shows no trace of homes and is sent no homeId',
    (tester) async {
      homes = null;
      await pumpApp(tester);
      await logIn(tester);

      expect(find.text('Piec'), findsWidgets);
      expect(key('active-home'), findsNothing);
      expect(homeIdsOf('/api/v1/devices'), [null]);
      expect(homeIdsOf('/api/v1/rooms'), [null]);
      expect(snapshotKeys(), {snapshotKey(null)});
      await unmount(tester);
    },
  );

  testWidgets('several homes: nothing is read before one is chosen; each '
      'home shows and keeps only its own data', (tester) async {
    await pumpApp(tester);
    await logIn(tester);

    expect(find.text('Wybierz dom'), findsOneWidget);
    expect(homeIdsOf('/api/v1/devices'), isEmpty);
    expect(homeIdsOf('/api/v1/rooms'), isEmpty);
    await expectAccessibilityGuidelines(tester);

    await tapKey(tester, 'home-choice-$homeA');

    expect(find.text('Piec domu A'), findsWidgets);
    expect(find.text('Twoja rola: Właściciel domu'), findsOneWidget);
    expect(homeIdsOf('/api/v1/devices'), [homeA]);
    expect(homeIdsOf('/api/v1/rooms'), [homeA]);

    await tapKey(tester, 'active-home');
    await tapKey(tester, 'home-choice-$homeB');

    expect(find.text('Piec domu B'), findsWidgets);
    expect(find.text('Piec domu A'), findsNothing);
    expect(find.text('Twoja rola: Tylko podgląd'), findsOneWidget);
    expect(homeIdsOf('/api/v1/devices'), [homeA, homeB]);
    expect(snapshotKeys(), {snapshotKey(homeA), snapshotKey(homeB)});
    expect(secrets[snapshotKey(homeA)], isNot(contains('domu B')));
    expect(secrets[snapshotKey(homeB)], isNot(contains('domu A')));
    await unmount(tester);
  });

  Future<void> pumpFor(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// A GI Core with two homes: without a `homeId` it lists both.
  void listBothHomesUnfiltered() {
    core.routes['GET /api/v1/devices'] = (request) {
      final id = request.uri.queryParameters['homeId'];
      return jsonReply(
        page([
          if (id != homeB) device(deviceA, 'Piec domu A', homeA),
          if (id != homeA) device(deviceB, 'Piec domu B', homeB),
        ]),
      );
    };
  }

  testWidgets('the shell shown while the homes are loading reads no home '
      'data', (tester) async {
    final answer = Completer<void>();
    final listed = core.routes['GET /api/v1/homes']!;
    core.routes['GET /api/v1/homes'] = (request) async {
      await answer.future;
      return await listed(request);
    };
    await pumpApp(tester);
    await tester.enterText(
      find.byType(TextFormField).first,
      'owner@gihome.test',
    );
    await tester.enterText(find.byType(TextFormField).last, 'Secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Zaloguj'));
    await pumpFor(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(homeIdsOf('/api/v1/devices'), isEmpty);
    expect(homeIdsOf('/api/v1/rooms'), isEmpty);

    answer.complete();
    await tester.pumpAndSettle();
    expect(find.text('Wybierz dom'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a GI Core upgraded to several homes: their devices are never '
      'listed together while the homes are read again', (tester) async {
    homes = null;
    final container = await pumpApp(tester);
    await logIn(tester);
    unawaited(container.read(authSessionProvider.notifier).logout());
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    homes = [home(homeA, 'Dom A'), home(homeB, 'Dom B')];
    listBothHomesUnfiltered();
    final answer = Completer<void>();
    final listed = core.routes['GET /api/v1/homes']!;
    core.routes['GET /api/v1/homes'] = (request) async {
      await answer.future;
      return await listed(request);
    };
    await tester.enterText(
      find.byType(TextFormField).first,
      'owner@gihome.test',
    );
    await tester.enterText(find.byType(TextFormField).last, 'Secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Zaloguj'));
    await pumpFor(tester);

    // The unfiltered list was really asked for and refused, with the error
    // shown instead of a list.
    expect(homeIdsOf('/api/v1/devices'), contains(null));
    expect(find.byType(ErrorState), findsWidgets);
    expect(find.text('Piec domu A'), findsNothing);
    expect(find.text('Piec domu B'), findsNothing);
    expect(snapshotKeys(), isEmpty);

    answer.complete();
    await tester.pumpAndSettle();
    expect(find.text('Wybierz dom'), findsOneWidget);

    await tapKey(tester, 'home-choice-$homeB');
    expect(find.text('Piec domu B'), findsWidgets);
    expect(find.text('Piec domu A'), findsNothing);
    await unmount(tester);
  });

  testWidgets('homes that cannot be read on the first try: an unfiltered '
      'list of several homes is not shown', (tester) async {
    listBothHomesUnfiltered();
    final listed = core.routes['GET /api/v1/homes']!;
    core.routes['GET /api/v1/homes'] = (_) =>
        jsonReply(errorEnvelope(500, 'HTTP_500'), status: 500);
    final container = await pumpApp(tester);
    await tester.enterText(
      find.byType(TextFormField).first,
      'owner@gihome.test',
    );
    await tester.enterText(find.byType(TextFormField).last, 'Secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Zaloguj'));
    await pumpFor(tester);

    // The unfiltered list was asked for, as on an older GI Core.
    expect(homeIdsOf('/api/v1/devices'), contains(null));
    expect(find.text('Piec domu A'), findsNothing);
    expect(find.text('Piec domu B'), findsNothing);
    expect(snapshotKeys(), isEmpty);

    core.routes['GET /api/v1/homes'] = listed;
    unawaited(container.read(homeContextProvider.notifier).refresh());
    await tester.pumpAndSettle();
    expect(find.text('Wybierz dom'), findsOneWidget);

    await tapKey(tester, 'home-choice-$homeA');
    expect(find.text('Piec domu A'), findsWidgets);
    expect(find.text('Piec domu B'), findsNothing);
    await unmount(tester);
  });

  Map<String, Object?> room(String name, String homeId) => {
    ...(fixtureJson('RoomsController_list/seeded.json')! as List).first
        as Map<String, Object?>,
    'id': 'room-$homeId',
    'homeId': homeId,
    'name': name,
  };

  testWidgets('homes that cannot be read on the first try: unfiltered rooms '
      'of several homes are refused', (tester) async {
    core.routes['GET /api/v1/rooms'] = (_) =>
        jsonReply([room('Pokój domu A', homeA), room('Pokój domu B', homeB)]);
    core.routes['GET /api/v1/homes'] = (_) =>
        jsonReply(errorEnvelope(500, 'HTTP_500'), status: 500);
    final container = await pumpApp(tester);
    await tester.enterText(
      find.byType(TextFormField).first,
      'owner@gihome.test',
    );
    await tester.enterText(find.byType(TextFormField).last, 'Secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Zaloguj'));
    await pumpFor(tester);

    expect(homeIdsOf('/api/v1/rooms'), contains(null));
    expect(container.read(roomsRepositoryProvider).lastRooms, isNull);
    expect(find.text('Pokój domu A'), findsNothing);
    expect(find.text('Pokój domu B'), findsNothing);
    await unmount(tester);
  });

  testWidgets('a GI Core upgraded to several homes: their automations are '
      'never listed together', (tester) async {
    homes = null;
    final container = await pumpApp(tester);
    await logIn(tester);
    unawaited(container.read(authSessionProvider.notifier).logout());
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    const rule = <String, Object?>{
      'enabled': false,
      'trigger': {'type': 'entity_value_changed', 'roleCode': 'none'},
      'conditions': <Object?>[],
      'actions': <Object?>[],
      'cooldownSeconds': 0,
      'createdAt': '2026-11-30T17:35:11.951Z',
      'updatedAt': '2026-11-30T17:35:11.951Z',
      'executions': <Object?>[],
    };
    core.routes['GET /api/v1/automations'] = (_) => jsonReply([
      {...rule, 'id': 'rule-a', 'homeId': homeA, 'name': 'Regula A'},
      {...rule, 'id': 'rule-b', 'homeId': homeB, 'name': 'Regula B'},
    ]);
    core.routes['GET /api/v1/homes'] = (_) =>
        jsonReply(errorEnvelope(500, 'HTTP_500'), status: 500);
    await tester.enterText(
      find.byType(TextFormField).first,
      'owner@gihome.test',
    );
    await tester.enterText(find.byType(TextFormField).last, 'Secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Zaloguj'));
    await pumpFor(tester);
    container.read(goRouterProvider).go(AppRoutes.automations);
    await pumpFor(tester);

    expect(homeIdsOf('/api/v1/automations'), contains(null));
    expect(find.text('Regula A'), findsNothing);
    expect(find.text('Regula B'), findsNothing);
    await unmount(tester);
  });

  testWidgets('a late answer for the previous home is ignored', (tester) async {
    held[homeA] = Completer<void>();
    final container = await pumpApp(tester);
    await logIn(tester);
    await tester.tap(key('home-choice-$homeA'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    unawaited(container.read(homeContextProvider.notifier).select(homeB));
    await tester.pumpAndSettle();
    held[homeA]!.complete();
    await tester.pumpAndSettle();

    expect(find.text('Piec domu B'), findsWidgets);
    expect(find.text('Piec domu A'), findsNothing);
    expect(snapshotKeys(), {snapshotKey(homeB)});
    await unmount(tester);
  });

  testWidgets('no home: explained, with a way to refresh and sign out', (
    tester,
  ) async {
    homes = [];
    await pumpApp(tester);
    await logIn(tester);

    expect(find.text('Brak dostępu'), findsOneWidget);
    expect(key('homes-logout'), findsOneWidget);
    expect(key('instances-open'), findsOneWidget);
    expect(homeIdsOf('/api/v1/devices'), isEmpty);
    await expectAccessibilityGuidelines(tester);

    homes = [home(homeB, 'Dom B', 'MEMBER')];
    await tapKey(tester, 'homes-refresh');

    expect(find.text('Piec domu B'), findsWidgets);
    expect(key('active-home'), findsOneWidget);
    // One home: a label, no switcher.
    await tapKey(tester, 'active-home');
    expect(key('home-choice-$homeB'), findsNothing);
    await unmount(tester);
  });

  testWidgets('no home: an invitation token brings the user into a home', (
    tester,
  ) async {
    homes = [];
    final bodies = <String>[];
    core.routes['POST /api/v1/homes/invitations/accept'] = (request) {
      bodies.add('${request.data}');
      homes = [home(homeB, 'Dom B', 'MEMBER')];
      return jsonReply({'homeId': homeB, 'role': 'MEMBER'});
    };
    await pumpApp(tester);
    await logIn(tester);

    await tapKey(tester, 'homes-accept-invitation');
    await tester.enterText(key('invite-token'), 'secret-token');
    await tester.pump();
    await tapKey(tester, 'invite-join');

    expect(bodies, ['{token: secret-token}']);
    expect(find.text('Piec domu B'), findsWidgets);
    expect(key('active-home'), findsOneWidget);
    // The token is neither kept nor shown anywhere.
    expect(find.textContaining('secret-token'), findsNothing);
    expect(secrets.values.any((v) => v.contains('secret-token')), isFalse);
    await unmount(tester);
  });

  testWidgets('no home: cancelling the invitation dialog changes nothing', (
    tester,
  ) async {
    homes = [];
    await pumpApp(tester);
    await logIn(tester);

    await tapKey(tester, 'homes-accept-invitation');
    await tapKey(tester, 'invite-cancel');

    expect(key('invite-token'), findsNothing);
    expect(find.text('Brak dostępu'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the members screen is reached from Settings', (tester) async {
    core.routes['GET /api/v1/homes/$homeA/members'] = (_) => jsonReply([
      {
        'userId': ownerUser['id'],
        'role': 'OWNER',
        'email': 'owner@gihome.test',
        'firstName': null,
        'lastName': null,
      },
    ]);
    final container = await pumpApp(tester);
    await logIn(tester);
    await tapKey(tester, 'home-choice-$homeA');

    container.read(goRouterProvider).go(AppRoutes.settings);
    await tester.pumpAndSettle();
    await tapKey(tester, 'settings-homes');

    expect(find.textContaining('owner@gihome.test'), findsWidgets);
    expect(find.text('Członkowie: Dom A'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('without homes the members route leads back to Settings', (
    tester,
  ) async {
    homes = null;
    final container = await pumpApp(tester);
    await logIn(tester);

    container.read(goRouterProvider).go(AppRoutes.homesManage);
    await tester.pumpAndSettle();

    expect(find.text('Dom i członkowie'), findsNothing);
    expect(find.text('Ustawienia'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('access revoked while a device is open: the app leaves it, '
      'says why, moves on and drops the cached data', (tester) async {
    core.routes['GET /api/v1/devices/$deviceA'] = (_) => jsonReply({
      ...fixtureJson('DevicesController_get/no_room_no_entities.json')!
          as Map<String, Object?>,
      'id': deviceA,
      'homeId': homeA,
    });
    final container = await pumpApp(tester);
    await logIn(tester);
    await tapKey(tester, 'home-choice-$homeA');
    container.read(goRouterProvider).go(AppRoutes.device(deviceA));
    await tester.pumpAndSettle();

    homes = [home(homeB, 'Dom B')];
    unawaited(container.read(homeContextProvider.notifier).refresh());
    await tester.pumpAndSettle();

    expect(key('home-left-screen'), findsOneWidget);
    expect(find.text('Piec domu B'), findsWidgets);
    expect(find.text('Piec domu A'), findsNothing);
    expect(snapshotKeys(), {snapshotKey(homeB)});

    homes = [];
    unawaited(container.read(homeContextProvider.notifier).refresh());
    await tester.pumpAndSettle();

    expect(find.text('Brak dostępu'), findsOneWidget);
    expect(snapshotKeys(), isEmpty);
    await unmount(tester);
  });

  testWidgets('a link to a device of another home leads back to Home', (
    tester,
  ) async {
    core.routes['GET /api/v1/devices/$deviceB'] = (_) => jsonReply({
      ...fixtureJson('DevicesController_get/no_room_no_entities.json')!
          as Map<String, Object?>,
      'id': deviceB,
      'homeId': homeB,
    });
    final container = await pumpApp(tester);
    await logIn(tester);
    await tapKey(tester, 'home-choice-$homeA');

    container.read(goRouterProvider).go(AppRoutes.device(deviceB));
    await tester.pumpAndSettle();

    expect(key('home-left-screen'), findsOneWidget);
    expect(find.text('Piec domu A'), findsWidgets);
    await unmount(tester);
  });

  testWidgets('the offline snapshot is the one of the selected home', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await logIn(tester);
    await tapKey(tester, 'home-choice-$homeA');
    await tapKey(tester, 'active-home');
    await tapKey(tester, 'home-choice-$homeB');

    Future<List<String>> offline() async {
      container.invalidate(offlineSnapshotProvider);
      final snapshot = await container.read(offlineSnapshotProvider.future);
      return [for (final d in snapshot!.devices.value) d.name];
    }

    final listener = container.listen(offlineSnapshotProvider, (_, _) {});
    addTearDown(listener.close);
    expect(await offline(), ['Piec domu B']);
    unawaited(container.read(homeContextProvider.notifier).select(homeA));
    await tester.pumpAndSettle();
    expect(await offline(), ['Piec domu A']);
    await unmount(tester);
  });

  testWidgets('another account finds nothing of the previous one', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await logIn(tester);
    await tapKey(tester, 'home-choice-$homeA');

    unawaited(container.read(authSessionProvider.notifier).logout());
    await tester.pumpAndSettle();
    // Let the file deletion finish outside the fake clock.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(snapshotKeys(), isEmpty);
    expect(secrets, isNot(contains(ScopeKey.homesKey(testProfile.profileId))));

    final other = <String, Object?>{...ownerUser, 'id': 'other-account'};
    user = other;
    homes = [home(homeA, 'Dom A'), home(homeB, 'Dom B')];
    core.requests.clear();
    await logIn(tester);

    // The other account's choice is not taken over.
    expect(find.text('Wybierz dom'), findsOneWidget);
    expect(find.text('Piec domu A'), findsNothing);
    expect(homeIdsOf('/api/v1/devices'), isEmpty);

    await tapKey(tester, 'home-choice-$homeB');
    expect(snapshotKeys(), {snapshotKey(homeB, of: other)});
    expect(
      container.read(applianceProfileProvider)!.lastUserId,
      'other-account',
    );
    await unmount(tester);
  });
}
