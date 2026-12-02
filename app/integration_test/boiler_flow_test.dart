import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/bootstrap.dart';
import 'package:gi_home/src/core/config/config_providers.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The GI Boiler screen in demo mode on a real target, without any GI Core:
/// demo → the shortcut on Home → the boiler screen, then the observation
/// boiler device → its schematic screen.
///
/// From `app/`:
/// `flutter test integration_test/boiler_flow_test.dart -d <device>`
/// `--flavor dev --dart-define-from-file=config/dev.json`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    bool gone = false,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (finder.evaluate().isEmpty != gone) {
      if (DateTime.now().isAfter(deadline)) {
        fail('Timed out after $timeout waiting for $finder (gone: $gone)');
      }
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> tapWhenVisible(WidgetTester tester, Finder finder) async {
    await waitFor(tester, finder);
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(finder.first);
    await tester.pump();
  }

  testWidgets('demo → GI Boiler device → boiler screen', (tester) async {
    await SharedPreferencesAsync().clear();
    await const FlutterSecureStorage().deleteAll();

    await runGiHome(config: AppConfig.fromEnvironment(AppFlavor.dev));
    final enter = find.byKey(const ValueKey('demo-enter'));
    await waitFor(tester, enter);
    await tapWhenVisible(tester, enter);

    final shortcut = find.byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> && key.value.startsWith('home-boiler-');
    });
    await tapWhenVisible(tester, shortcut);
    await waitFor(
      tester,
      find.byKey(const ValueKey('boiler-observation-banner')),
    );
    // The shortcut leads below the device: back twice ends on Home.
    await tapWhenVisible(tester, find.byType(BackButton));
    await waitFor(tester, find.byKey(const ValueKey('device-boiler')));
    await tapWhenVisible(tester, find.byType(BackButton));
    // The details are gone once the pop has settled.
    await waitFor(
      tester,
      find.byKey(const ValueKey('device-boiler')),
      gone: true,
    );

    final device = find.text('GI Boiler (obserwacja)');
    await waitFor(tester, find.text('Sterownik kotłowni'));
    await tester.scrollUntilVisible(
      device,
      300,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tapWhenVisible(tester, device);

    await tapWhenVisible(tester, find.byKey(const ValueKey('device-boiler')));
    await waitFor(
      tester,
      find.byKey(const ValueKey('boiler-observation-banner')),
    );
    expect(find.byKey(const ValueKey('boiler-no-data')), findsNothing);

    await tapWhenVisible(tester, find.byType(BackButton));
    await waitFor(tester, find.byKey(const ValueKey('device-boiler')));
  });
}
