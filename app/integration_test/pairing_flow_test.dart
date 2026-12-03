import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/bootstrap.dart';
import 'package:gi_home/src/core/config/config_providers.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// "Add device" and unpairing end to end in demo mode on a real target, in
/// real time and without any GI Core: demo → Home → code → waiting → the new
/// device → unpair → exit.
///
/// Needs no backend or credentials, from `app/`:
/// `flutter test integration_test/pairing_flow_test.dart -d <device>`
/// `--flavor dev --dart-define-from-file=config/dev.json`
///
/// It prints `SHOT_<name>` and holds still for a moment, so that a script on
/// the host can take a screenshot there.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 40),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) {
        fail('Timed out after $timeout waiting for $finder');
      }
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> settle(WidgetTester tester, [int ticks = 5]) async {
    for (var i = 0; i < ticks; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await settle(tester);
    // Read by the host script.
    // ignore: avoid_print
    print('SHOT_$name');
    await settle(tester, 25);
  }

  Future<void> tapWhenVisible(WidgetTester tester, Finder finder) async {
    await waitFor(tester, finder);
    // Centred, not scrolled to the edge: a pinned app bar would cover it.
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await settle(tester);
    await tester.tap(finder.first);
    await tester.pump();
  }

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).hitTestable().first,
      maxScrolls: 80,
    );
    await settle(tester);
  }

  testWidgets('demo → add device → confirm → new device → unpair', (
    tester,
  ) async {
    // On a real target the binding leaves the platform keyboard in place;
    // `enterText` needs the simulated one.
    tester.testTextInput.register();
    addTearDown(tester.testTextInput.unregister);
    await SharedPreferencesAsync().clear();
    await const FlutterSecureStorage().deleteAll();

    await runGiHome(config: AppConfig.fromEnvironment(AppFlavor.dev));
    final enter = find.byKey(const ValueKey('demo-enter'));
    await waitFor(tester, enter);
    await tapWhenVisible(tester, enter);
    await waitFor(tester, find.byKey(const ValueKey('demo-banner')));
    await waitFor(tester, find.text('Sterownik kotłowni'));
    await settle(tester, 10);

    final add = find.byKey(const ValueKey('home-add-device'));
    await scrollTo(tester, add);
    await tapWhenVisible(tester, add);

    final code = find.byKey(const ValueKey('pairing-code'));
    await waitFor(tester, code);
    final l10n = AppLocalizations.of(tester.element(code));
    await tester.enterText(code, '4f7k2pq9');
    await tester.enterText(
      find.byKey(const ValueKey('pairing-name')),
      'Kocioł testowy',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(tester, 10);
    expect(find.text('4F7K-2PQ9'), findsOneWidget);
    await shot(tester, 'enter_code');

    await tapWhenVisible(tester, find.byKey(const ValueKey('pairing-submit')));
    await waitFor(tester, find.byKey(const ValueKey('pairing-waiting')));
    await shot(tester, 'waiting');

    // The simulated device confirms by itself; the app then opens it.
    final awaiting = find.text(l10n.deviceAwaitingFirstReport);
    await waitFor(
      tester,
      find.text('Kocioł testowy'),
      timeout: const Duration(seconds: 60),
    );
    await settle(tester, 10);
    await scrollTo(tester, awaiting);
    await shot(tester, 'success');

    final unpair = find.byKey(const ValueKey('device-unpair'));
    await scrollTo(tester, unpair);
    await tapWhenVisible(tester, unpair);
    final confirm = find.byKey(const ValueKey('unpair-confirm'));
    await waitFor(tester, confirm);
    await shot(tester, 'unpair');
    await tester.tap(confirm);
    await waitFor(tester, find.text(l10n.unpairDone));
    await shot(tester, 'unpaired');
    expect(unpair, findsNothing);

    await tapWhenVisible(tester, find.byKey(const ValueKey('demo-exit')));
    await waitFor(tester, enter);
  });
}
