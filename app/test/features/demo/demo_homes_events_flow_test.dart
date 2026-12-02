import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/connection_ladder.dart';
import 'package:gi_home/src/features/appliance/data/host_resolver.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/demo/data/demo_core.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/test_app.dart';
import 'demo_core_test.dart' show demoFixtures;

class _NoSecureStorage extends Mock implements FlutterSecureStorage;

/// The demo's events and home members through the real app and router. Only the
/// clock, the fixture loader and the platform are replaced; the demo's own
/// transport is the one under test.
void main() {
  late DateTime now;
  late _NoSecureStorage secureStorage;
  late Directory reportRoot;

  setUp(() {
    now = DateTime.utc(2026, 11, 20, 8);
    secureStorage = _NoSecureStorage();
    reportRoot = Directory.systemTemp.createTempSync('gi-demo-');
    addTearDown(() => reportRoot.deleteSync(recursive: true));
  });

  Future<(ProviderContainer, SharedPreferencesWithCache)> pumpApp(
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pl')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view
      ..physicalSize = const Size(1200, 6000)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final prefs = (await tester.runAsync(inMemoryPreferences))!;
    await tester.pumpWidget(
      ProviderScope(
        retry: (retryCount, error) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appInfoProvider.overrideWithValue(testAppInfo),
          secureStorageProvider.overrideWithValue(secureStorage),
          clockProvider.overrideWithValue(() => now),
          demoFixturesLoaderProvider.overrideWithValue(
            () async => demoFixtures(),
          ),
          reportDirectoryProvider.overrideWithValue(() async => reportRoot),
          hostResolverProvider.overrideWithValue(const StaticHostResolver({})),
        ],
        child: const GiHomeApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GiHomeApp)),
    );
    return (container, prefs);
  }

  /// Lets [duration] pass on the demo's clock and the test's timers.
  Future<void> advance(WidgetTester tester, Duration duration) async {
    now = now.add(duration);
    await tester.pump(duration);
    await tester.pump();
  }

  /// Advances a second at a time until [finder] matches (or, with [gone],
  /// stops matching).
  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    bool gone = false,
  }) async {
    for (var i = 0; i < 30; i++) {
      if (finder.evaluate().isEmpty == gone) return;
      await advance(tester, const Duration(seconds: 1));
    }
    fail('Timed out waiting for $finder (gone: $gone)');
  }

  Future<void> enterDemo(WidgetTester tester) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('demo-enter')));
    await tester.tap(find.byKey(const ValueKey('demo-enter')));
    await waitFor(tester, find.text('GI Boiler (obserwacja)'));
  }

  testWidgets('the demo boiler has a journal with more than a page', (
    tester,
  ) async {
    await enterDemo(tester);

    await tester.tap(find.text('GI Boiler (obserwacja)'));
    await waitFor(tester, find.byKey(const ValueKey('device-events')));
    await tester.ensureVisible(find.byKey(const ValueKey('device-events')));
    await tester.tap(find.byKey(const ValueKey('device-events')));
    await waitFor(tester, find.byKey(const ValueKey('events-count')));

    expect(
      find.text('Najnowsze zdarzenia: 100, od najnowszego.'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('events-more')),
      600,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 200,
    );
    await tester.tap(find.byKey(const ValueKey('events-more')));
    await waitFor(
      tester,
      find.byKey(const ValueKey('events-more')),
      gone: true,
    );
    // 160 entries are fewer than the next limit: nothing is cut off.
    expect(find.byKey(const ValueKey('events-truncated')), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('the demo owner manages the members and joins a home', (
    tester,
  ) async {
    await enterDemo(tester);

    await tester.tap(find.text('Ustawienia'));
    await waitFor(tester, find.byKey(const ValueKey('settings-homes')));
    await tester.ensureVisible(find.byKey(const ValueKey('settings-homes')));
    await tester.tap(find.byKey(const ValueKey('settings-homes')));
    await waitFor(tester, find.text('Anna Kowalska'));

    expect(find.text('Członkowie: Mój dom'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('member-menu-demo-member')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('member-role-viewer')));
    await waitFor(tester, find.text('Rola zmieniona.'));
    expect(find.text('anna@gi-home.invalid · Tylko podgląd'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('accept-invitation')));
    await tester.tap(find.byKey(const ValueKey('accept-invitation')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('invite-token')),
      'DEMO-INVITATION',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('invite-join')));
    await waitFor(
      tester,
      find.text('Dołączono do domu. Twoja rola: Domownik.'),
    );
    await waitFor(
      tester,
      find.byKey(const ValueKey('manage-home-${DemoCore.demoInvitedHomeId}')),
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });
}
