import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/app/router/app_router.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/connection_ladder.dart';
import 'package:gi_home/src/features/appliance/data/host_resolver.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/test_app.dart';
import 'demo_core_test.dart' show boilerId, demoFixtures;

class _NoSecureStorage extends Mock implements FlutterSecureStorage;

/// The v1.1 management flows through the real app in demo mode: automations
/// (enable with its consequence sheet, disable, delete), rooms (create,
/// duplicate name, rename, move a device) and the update card. The same
/// flows run on a device in `integration_test/management_flow_test.dart`.
void main() {
  final l10n = lookupAppLocalizations(const Locale('pl'));
  late DateTime now;
  late Directory reportRoot;

  setUp(() {
    now = DateTime.utc(2026, 11, 20, 8);
    reportRoot = Directory.systemTemp.createTempSync('gi-demo-');
    addTearDown(() => reportRoot.deleteSync(recursive: true));
  });

  /// The demo fixtures with the pending appliance update as the status.
  String fixturesWithUpdate() {
    final json = jsonDecode(demoFixtures()) as Map<String, Object?>;
    json['updatesStatus'] = json['updatesStatusAvailable'];
    return jsonEncode(json);
  }

  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    bool gone = false,
  }) async {
    for (var i = 0; i < 30; i++) {
      if (finder.evaluate().isEmpty == gone) return;
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
    }
    fail('Timed out waiting for $finder (gone: $gone)');
  }

  Future<ProviderContainer> pumpDemo(WidgetTester tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pl')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view
      ..physicalSize = const Size(1200, 3600)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final prefs = (await tester.runAsync(inMemoryPreferences))!;
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appInfoProvider.overrideWithValue(testAppInfo),
          secureStorageProvider.overrideWithValue(_NoSecureStorage()),
          clockProvider.overrideWithValue(() => now),
          demoFixturesLoaderProvider.overrideWithValue(
            () async => fixturesWithUpdate(),
          ),
          reportDirectoryProvider.overrideWithValue(() async => reportRoot),
          hostResolverProvider.overrideWithValue(const StaticHostResolver({})),
        ],
        child: const GiHomeApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('demo-enter')));
    await waitFor(tester, find.text('Sterownik kotłowni'));
    return ProviderScope.containerOf(tester.element(find.byType(GiHomeApp)));
  }

  /// Scrolls a lazily built list until [finder] exists.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isNotEmpty) return;
    await tester.dragUntilVisible(
      finder,
      find.byType(Scrollable).hitTestable().first,
      const Offset(0, -300),
    );
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await reveal(tester, finder);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pump();
  }

  Finder inRule(String id, Finder matching) => find.descendant(
    of: find.byKey(ValueKey('automation-$id')),
    matching: matching,
  );

  testWidgets('automations: enable asks first, disable does not, delete '
      'confirms', (tester) async {
    final container = await pumpDemo(tester);

    container.read(goRouterProvider).go(AppRoutes.settings);
    await tester.pumpAndSettle();
    // The pending appliance update shows on the card.
    await reveal(tester, find.byKey(const ValueKey('settings-updates')));
    await waitFor(
      tester,
      find.byKey(const ValueKey('settings-updates-available')),
    );
    await tapKey(tester, 'settings-automations');
    const off = 'cdemoautomation00000002';
    await waitFor(tester, find.byKey(const ValueKey('automation-$off')));
    expect(
      inRule(off, find.text(l10n.automationsDisabledBadge)),
      findsOneWidget,
    );

    // Enabling: the sheet with its consequences, nothing changes before
    // the server answers.
    await tapKey(tester, 'automation-switch-$off');
    await tester.pumpAndSettle();
    const confirm = ValueKey('automation-enable-confirm');
    expect(find.byKey(confirm), findsOneWidget);
    expect(
      inRule(off, find.text(l10n.automationsDisabledBadge)),
      findsOneWidget,
    );
    await tester.tap(find.byKey(confirm));
    await waitFor(tester, inRule(off, find.text(l10n.automationsEnabledBadge)));
    expect(inRule(off, find.text(l10n.automationsDisabledBadge)), findsNothing);

    // Disabling is the safe direction: no sheet.
    await tapKey(tester, 'automation-switch-$off');
    await waitFor(
      tester,
      inRule(off, find.text(l10n.automationsDisabledBadge)),
    );
    expect(find.byKey(confirm), findsNothing);

    // Deleting needs a confirmation and removes the row.
    const doomed = 'cdemoautomation00000004';
    await tapKey(tester, 'automation-delete-$doomed');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('automation-delete-confirm')));
    await waitFor(
      tester,
      find.byKey(const ValueKey('automation-$doomed')),
      gone: true,
    );
    expect(find.byKey(const ValueKey('automation-$off')), findsOneWidget);
  });

  testWidgets('rooms: create, duplicate, rename and move a device', (
    tester,
  ) async {
    final container = await pumpDemo(tester);

    container.read(goRouterProvider).go(AppRoutes.settings);
    await tester.pumpAndSettle();

    await tapKey(tester, 'settings-rooms');
    await waitFor(tester, find.byKey(const ValueKey('rooms-add')));

    Future<void> submitRoom(String name) async {
      // A snack bar of the previous step moves the button.
      ScaffoldMessenger.of(
        tester.element(find.byKey(const ValueKey('rooms-add'))),
      ).clearSnackBars();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rooms-add')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('room-name-field')),
        name,
      );
      await tester.tap(find.byKey(const ValueKey('room-form-save')));
    }

    await submitRoom('Test E2E');
    await waitFor(
      tester,
      find.byKey(const ValueKey('room-name-field')),
      gone: true,
    );
    expect(find.text('Test E2E'), findsOneWidget);

    // The same name again: an inline error, the dialog stays.
    await submitRoom('Test E2E');
    await waitFor(tester, find.text(l10n.roomsNameTaken));
    expect(find.byKey(const ValueKey('room-form-save')), findsOneWidget);
    await tester.tap(find.text(l10n.actionCancel));
    await tester.pumpAndSettle();

    // Rename.
    await tester.tap(find.byTooltip(l10n.roomsEdit('Test E2E')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('room-name-field')),
      'Test E2E 2',
    );
    await tester.tap(find.byKey(const ValueKey('room-form-save')));
    await waitFor(
      tester,
      find.byKey(const ValueKey('room-name-field')),
      gone: true,
    );
    expect(find.text('Test E2E 2'), findsOneWidget);
    expect(find.text('Test E2E'), findsNothing);

    // Move the boiler controller into it and back out.
    unawaited(
      container.read(goRouterProvider).push(AppRoutes.device(boilerId)),
    );
    await tester.pumpAndSettle();
    await waitFor(tester, find.text('Sterownik kotłowni'));
    await tester.pump(const Duration(seconds: 3));
    await reveal(tester, find.byKey(const ValueKey('device-room-row')));
    for (final (pick, expected) in [
      (find.text('Test E2E 2'), 'Test E2E 2'),
      (find.byKey(const ValueKey('room-option-none')), l10n.homeNoRoom),
    ]) {
      await tapKey(tester, 'device-room-row');
      await tester.pumpAndSettle();
      await tester.tap(pick.last);
      await waitFor(
        tester,
        find.byKey(const ValueKey('room-option-none')),
        gone: true,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('device-room-row')),
          matching: find.text(expected),
        ),
        findsOneWidget,
      );
    }
    expect(container.read(demoModeProvider), isNotNull);
    expect(
      container.read(routeGuardStateProvider).session,
      SessionPhase.signedIn,
    );
  });
}
