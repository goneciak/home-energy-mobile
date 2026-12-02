import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/appliance/application/connection_ladder.dart';
import 'package:gi_home/src/features/appliance/data/host_resolver.dart';
import 'package:gi_home/src/features/demo/application/demo_mode.dart';
import 'package:gi_home/src/features/diagnostics/application/diagnostics_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/test_app.dart';
import 'demo_core_test.dart' show demoFixtures;

class _NoSecureStorage extends Mock implements FlutterSecureStorage;

/// The demo's GI Boiler through the real app and router. Only the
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

  testWidgets('Home offers the demo boiler as a shortcut', (tester) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('demo-enter')));
    await tester.tap(find.byKey(const ValueKey('demo-enter')));
    final shortcut = find.byKey(
      const ValueKey('home-boiler-9d3c6a52-1f0e-4c8b-a6d2-0b7e5f4a1c04'),
    );
    await waitFor(tester, shortcut);
    await tester.ensureVisible(shortcut);
    await tester.pump();
    await tester.tap(shortcut);
    await waitFor(
      tester,
      find.byKey(const ValueKey('boiler-observation-banner')),
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('the demo boiler opens the read-only view', (tester) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('demo-enter')));
    await tester.tap(find.byKey(const ValueKey('demo-enter')));
    await waitFor(tester, find.text('GI Boiler (obserwacja)'));

    await tester.tap(find.text('GI Boiler (obserwacja)'));
    await waitFor(tester, find.byKey(const ValueKey('device-boiler')));
    await tester.ensureVisible(find.byKey(const ValueKey('device-boiler')));
    await tester.tap(find.byKey(const ValueKey('device-boiler')));
    await waitFor(
      tester,
      find.byKey(const ValueKey('boiler-observation-banner')),
    );

    expect(find.byKey(const ValueKey('boiler-no-data')), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('boiler-read-only')),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tylko odczyt'), findsOneWidget);
    expect(find.text('Brak alarmów'), findsOneWidget);
    expect(find.byType(Switch), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });
}
