import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/bootstrap.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/core/config/config_providers.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/features/devices/presentation/device_tile.dart';
import 'package:gi_home/src/features/homes/application/home_context_notifier.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/home_selection.dart';

/// Events and home management against a multi-home GI Core (the contract
/// stack started with `-MultiHome`): login → the seeded home → a device's
/// event history → Settings → Homes: the homes listed, the seeded one renamed
/// and renamed back, and a device move opened and cancelled.
///
/// From `app/`, as `app_flow_test.dart`:
/// `flutter test integration_test/events_homes_flow_test.dart -d <device>`
/// `--flavor dev --dart-define-from-file=config/dev.json`
/// `--dart-define-from-file=../tools/backend/dev.env`
/// `--dart-define=GI_CORE_ADDRESS=10.0.2.2:<port>`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const email = String.fromEnvironment('GI_DEV_EMAIL');
  const password = String.fromEnvironment('GI_DEV_PASSWORD');
  const address = String.fromEnvironment(
    'GI_CORE_ADDRESS',
    defaultValue: '10.0.2.2:3000',
  );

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

  Finder anyLanguageText(String Function(AppLocalizations l10n) pick) {
    final texts = {
      for (final code in const ['pl', 'en'])
        pick(lookupAppLocalizations(Locale(code))),
    };
    return find.byWidgetPredicate(
      (widget) => widget is Text && texts.contains(widget.data),
    );
  }

  Finder keyed(bool Function(String key) test) => find.byWidgetPredicate((w) {
    final key = w.key;
    return key is ValueKey<String> && test(key.value);
  });

  Future<void> tapWhenVisible(WidgetTester tester, Finder finder) async {
    await waitFor(tester, finder);
    ScaffoldMessenger.maybeOf(tester.element(finder.first))?.clearSnackBars();
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(finder.first);
    await tester.pump();
  }

  testWidgets('login → events → home management with a rename', (tester) async {
    expect(
      email.isNotEmpty && password.isNotEmpty,
      isTrue,
      reason: 'Pass GI_DEV_EMAIL and GI_DEV_PASSWORD with --dart-define.',
    );
    tester.testTextInput.register();
    addTearDown(tester.testTextInput.unregister);
    await SharedPreferencesAsync().clear();
    await const FlutterSecureStorage().deleteAll();

    await runGiHome(config: AppConfig.fromEnvironment(AppFlavor.dev));
    await waitFor(tester, find.byType(TextFormField));
    final l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).first),
    );
    await tester.enterText(find.byType(TextFormField), address);
    await tapWhenVisible(tester, find.text(l10n.connectSubmit));
    await tapWhenVisible(tester, find.text(l10n.connectConfirmYes));
    await waitFor(tester, find.text(l10n.loginTitle));
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(find.byType(TextFormField).last, password);
    await tapWhenVisible(
      tester,
      find.widgetWithText(FilledButton, l10n.loginSubmit),
    );
    await chooseSeededHome(tester);

    final lamp = find.descendant(
      of: find.byType(DeviceTile),
      matching: find.text('Lampa w salonie'),
    );
    await waitFor(tester, keyed((key) => key.startsWith('device-')));
    await tester.scrollUntilVisible(
      lamp,
      300,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tapWhenVisible(tester, lamp);

    // Event history: a list or its empty state.
    await tapWhenVisible(tester, find.byKey(const ValueKey('device-events')));
    await waitFor(
      tester,
      keyed((key) => key == 'events-empty' || key == 'events-count'),
    );
    await tapWhenVisible(tester, find.byType(BackButton));
    await waitFor(tester, find.byKey(const ValueKey('device-events')));
    await tapWhenVisible(tester, find.byType(BackButton));

    // Home management lists the homes of the account.
    await tapWhenVisible(tester, anyLanguageText((l) => l.navSettings));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-homes')),
      300,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tapWhenVisible(tester, find.byKey(const ValueKey('settings-homes')));
    await waitFor(tester, keyed((key) => key.startsWith('manage-home-')));

    // Rename the seeded home, then give it its name back.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GiHomeApp)),
      listen: false,
    );
    final home = (container.read(homeContextProvider) as HomesActive).home;
    final tile = find.byKey(ValueKey('manage-home-${home.id}'));
    Future<void> rename(String name) async {
      await tapWhenVisible(
        tester,
        find.byKey(ValueKey('rename-home-${home.id}')),
      );
      final field = find.byKey(const ValueKey('rename-name'));
      await waitFor(tester, field);
      await tester.enterText(field, name);
      await tester.pump(const Duration(milliseconds: 300));
      await tapWhenVisible(
        tester,
        find.byKey(const ValueKey('rename-confirm')),
      );
      await waitFor(tester, field, gone: true);
      await waitFor(
        tester,
        find.descendant(of: tile, matching: find.text(name)),
      );
    }

    await rename('Dom po zmianie');
    await rename(home.name);

    // Moving a device is offered up to the confirmation, then cancelled.
    final movable = keyed((key) => key.startsWith('move-device-'));
    await tester.scrollUntilVisible(
      movable.first,
      300,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tapWhenVisible(tester, movable);
    await tapWhenVisible(
      tester,
      keyed((key) => key.startsWith('move-target-')),
    );
    final cancel = find.byKey(const ValueKey('confirm-cancel'));
    await tapWhenVisible(tester, cancel);
    await waitFor(tester, cancel, gone: true);
    await waitFor(tester, movable);
  });
}
