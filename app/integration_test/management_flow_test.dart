import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/bootstrap.dart';
import 'package:gi_home/src/core/config/config_providers.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The v1.1 management flows in demo mode on a real target, in real time and
/// without any GI Core: automations (enable behind its consequence sheet,
/// disable, delete), rooms (create, duplicate name, rename, move a device)
/// and the update card.
///
/// Needs no backend or credentials, from `app/`:
/// `flutter test integration_test/management_flow_test.dart -d <device>`
/// `--flavor dev --dart-define-from-file=config/dev.json`
/// on an Android or iOS target. The demo is always the owner, so the USER
/// side (no automations entry, no add-room button, no update card) and the
/// "update available" card are covered under `flutter test` by
/// `test/features/settings/settings_screen_test.dart`,
/// `test/features/rooms/rooms_screen_test.dart` and
/// `test/features/demo/management_flow_test.dart`.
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
        final visible = find
            .byType(Text)
            .evaluate()
            .map((e) => (e.widget as Text).data)
            .whereType<String>()
            .join(' | ');
        fail(
          'Timed out after $timeout waiting for $finder (gone: $gone). '
          'Visible: $visible',
        );
      }
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// Text in either app language: the demo user's profile language (Polish)
  /// replaces the phone's as soon as the demo starts.
  Finder anyLanguageText(String Function(AppLocalizations l10n) pick) {
    final texts = {
      for (final code in const ['pl', 'en'])
        pick(lookupAppLocalizations(Locale(code))),
    };
    return find.byWidgetPredicate(
      (widget) => widget is Text && texts.contains(widget.data),
    );
  }

  Finder anyLanguageTooltip(String Function(AppLocalizations l10n) pick) {
    final texts = {
      for (final code in const ['pl', 'en'])
        pick(lookupAppLocalizations(Locale(code))),
    };
    return find.byWidgetPredicate(
      (widget) => widget is Tooltip && texts.contains(widget.message),
    );
  }

  /// Scrolls a lazily built list until [finder] exists, then centres it.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await waitFor(tester, find.byType(Scrollable).hitTestable());
      // The page may keep its scroll position below the target: start at the
      // top, then scroll down until the target is built.
      for (var i = 0; i < 8; i++) {
        await tester.drag(
          find.byType(Scrollable).hitTestable().first,
          const Offset(0, 600),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.dragUntilVisible(
        finder,
        find.byType(Scrollable).hitTestable().first,
        const Offset(0, -300),
      );
    }
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final finder = find.byKey(ValueKey(key));
    await reveal(tester, finder);
    // A detail page that reloads after a write may rebuild its rows.
    await waitFor(tester, finder);
    // A post-login snack bar (the sessions offer) may cover the target.
    ScaffoldMessenger.maybeOf(tester.element(finder.first))?.clearSnackBars();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(finder);
    await tester.pump();
  }

  Future<void> tapText(WidgetTester tester, Finder finder) async {
    await waitFor(tester, finder);
    await tester.tap(finder.last);
    await tester.pump();
  }

  Finder inRule(String id, Finder matching) => find.descendant(
    of: find.byKey(ValueKey('automation-$id')),
    matching: matching,
  );

  testWidgets('automations and rooms in the demo', (tester) async {
    // Clean state: no appliance profile, so the app opens on "Connect".
    await SharedPreferencesAsync().clear();
    await const FlutterSecureStorage().deleteAll();

    await runGiHome(config: AppConfig.fromEnvironment(AppFlavor.dev));
    final enter = find.byKey(const ValueKey('demo-enter'));
    await waitFor(tester, enter);
    await tapKey(tester, 'demo-enter');
    await waitFor(tester, find.text('Sterownik kotłowni'));

    // Settings: the update card is there for the owner (the demo has no
    // appliance Supervisor, so it has no data).
    await tapText(tester, anyLanguageText((l) => l.navSettings));
    await reveal(tester, find.byKey(const ValueKey('settings-updates')));
    expect(
      find.byKey(const ValueKey('settings-updates-unknown')),
      findsOneWidget,
    );

    // Automations: enabling asks first and changes nothing until the answer.
    await tapKey(tester, 'settings-automations');
    const off = 'cdemoautomation00000002';
    await waitFor(tester, find.byKey(const ValueKey('automation-$off')));
    expect(
      inRule(off, anyLanguageText((l) => l.automationsDisabledBadge)),
      findsOneWidget,
    );
    await tapKey(tester, 'automation-switch-$off');
    const confirm = ValueKey('automation-enable-confirm');
    await waitFor(tester, find.byKey(confirm));
    expect(
      inRule(off, anyLanguageText((l) => l.automationsDisabledBadge)),
      findsOneWidget,
    );
    await tapKey(tester, 'automation-enable-confirm');
    await waitFor(
      tester,
      inRule(off, anyLanguageText((l) => l.automationsEnabledBadge)),
    );

    // Disabling needs no sheet.
    await tapKey(tester, 'automation-switch-$off');
    await waitFor(
      tester,
      inRule(off, anyLanguageText((l) => l.automationsDisabledBadge)),
    );
    expect(find.byKey(confirm), findsNothing);

    // Deleting asks and removes the row.
    const doomed = 'cdemoautomation00000004';
    await tapKey(tester, 'automation-delete-$doomed');
    final deleteConfirm = find.byKey(
      const ValueKey('automation-delete-confirm'),
    );
    await waitFor(tester, deleteConfirm);
    await tapKey(tester, 'automation-delete-confirm');
    await waitFor(
      tester,
      find.byKey(const ValueKey('automation-$doomed')),
      gone: true,
    );

    // Rooms: create, duplicate, rename.
    // Not tester.pageBack(): it looks for package:flutter/material.dart's
    // BackButton, while the app's AppBar uses package:material_ui's.
    await tester.tap(find.byType(BackButton).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tapKey(tester, 'settings-rooms');
    await waitFor(tester, find.byKey(const ValueKey('rooms-add')));

    Future<void> submitRoom(String name) async {
      await tapKey(tester, 'rooms-add');
      await waitFor(tester, find.byKey(const ValueKey('room-name-field')));
      await tester.enterText(
        find.byKey(const ValueKey('room-name-field')),
        name,
      );
      await tapKey(tester, 'room-form-save');
    }

    await submitRoom('Test E2E');
    await waitFor(
      tester,
      find.byKey(const ValueKey('room-name-field')),
      gone: true,
    );
    expect(find.text('Test E2E'), findsOneWidget);

    ScaffoldMessenger.of(
      tester.element(find.byKey(const ValueKey('rooms-add'))),
    ).clearSnackBars();
    await tester.pump(const Duration(milliseconds: 500));
    await submitRoom('Test E2E');
    await waitFor(tester, anyLanguageText((l) => l.roomsNameTaken));
    await tapText(tester, anyLanguageText((l) => l.actionCancel));
    await waitFor(
      tester,
      find.byKey(const ValueKey('room-name-field')),
      gone: true,
    );

    await tester.tap(anyLanguageTooltip((l) => l.roomsEdit('Test E2E')));
    await waitFor(tester, find.byKey(const ValueKey('room-name-field')));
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
    expect(find.text('Test E2E'), findsNothing);

    // Move the boiler controller into the room and back to "unassigned".
    // Not tester.pageBack(): it looks for package:flutter/material.dart's
    // BackButton, while the app's AppBar uses package:material_ui's.
    await tester.tap(find.byType(BackButton).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tapText(tester, anyLanguageText((l) => l.navHome));
    final controller = find.text('Sterownik kotłowni');
    await waitFor(tester, controller);
    await tester.tap(controller.first);
    await reveal(tester, find.byKey(const ValueKey('device-room-row')));
    for (final (pick, expected) in [
      (find.text('Test E2E 2'), find.text('Test E2E 2')),
      (
        find.byKey(const ValueKey('room-option-none')),
        anyLanguageText((l) => l.homeNoRoom),
      ),
    ]) {
      await tapKey(tester, 'device-room-row');
      await waitFor(tester, find.byKey(const ValueKey('room-option-none')));
      // The sheet scrolls: bring the option into view before tapping it.
      await Scrollable.ensureVisible(tester.element(pick.last), alignment: 0.5);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(pick.last);
      await waitFor(
        tester,
        find.byKey(const ValueKey('room-option-none')),
        gone: true,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('device-room-row')),
          matching: expected,
        ),
        findsOneWidget,
      );
    }
  });
}
