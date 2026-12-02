import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/app/gi_home_app.dart';
import 'package:gi_home/src/app/router/app_router.dart';
import 'package:gi_home/src/app/router/route_guard.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The GI Core a homes flow runs against: a mock_core with two homes, whose
/// generation and access rules the flow changes. The same steps run headless
/// (`test/app/mock_core_flow_test.dart`) and on a device
/// (`integration_test/homes_flow_test.dart`).
abstract interface class FlowCore {
  /// The address typed on the connect screen.
  String get address;

  Future<void> setLegacy({required bool legacy});

  /// `owner`, `member`, `viewer`, or `null` to take the access away.
  Future<void> setRole(String email, String homeId, String? role);

  Future<void> revokeSessions(String email);
}

/// The home ids of `MockCore.defaultHomeId` and `MockCore.secondHomeId`.
const flowFirstHome = 'd1000000-0000-4000-8000-000000000001';
const flowSecondHome = 'd2000000-0000-4000-8000-000000000002';

/// A device of each home of a two-home mock_core.
const _firstDevice = 'Lampa w salonie';
const _secondDevice = 'Sterownik kotłowni';

const _email = 'owner@gihome.test';
const _password = 'Flow-password-1';

/// The steps of a flow, working both with a fake clock and in real time.
final class FlowDriver {
  new(this.tester);

  final WidgetTester tester;

  Finder key(String value) => find.byKey(ValueKey(value));

  /// Text in either app language: the UI follows the profile language.
  Finder text(String Function(AppLocalizations l10n) pick) {
    final texts = {
      for (final code in const ['pl', 'en'])
        pick(lookupAppLocalizations(Locale(code))),
    };
    return find.byWidgetPredicate(
      (widget) => widget is Text && texts.contains(widget.data),
    );
  }

  Future<void> waitFor(Finder finder, {bool gone = false}) async {
    for (var i = 0; finder.evaluate().isEmpty != gone; i++) {
      if (i == 300) fail('Timed out waiting for $finder (gone: $gone)');
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Lets route transitions finish.
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(Finder finder) async {
    await waitFor(finder);
    await settle();
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await settle();
    await tester.tap(finder.first);
    await settle();
  }

  /// Connect screen: types [address] and confirms the appliance found there.
  Future<void> connect(String address) async {
    await waitFor(find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), address);
    await tap(text((l) => l.connectSubmit));
    await tap(text((l) => l.connectConfirmYes));
  }

  Future<void> logIn() async {
    await waitFor(text((l) => l.loginTitle));
    await settle();
    await tester.enterText(find.byType(TextFormField).first, _email);
    await tester.enterText(find.byType(TextFormField).last, _password);
    await tap(
      find.ancestor(
        of: text((l) => l.loginSubmit),
        matching: find.byType(FilledButton),
      ),
    );
  }

  Future<void> openInstances() async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GiHomeApp)),
    );
    unawaited(container.read(goRouterProvider).push(AppRoutes.instances));
    await settle();
  }

  /// Leaves the app and returns to it, which reads the homes again.
  Future<void> resume() async {
    const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await settle();
  }
}

/// An older GI Core: connect and log in, with no trace of homes.
Future<void> runOldCoreFlow(WidgetTester tester, FlowCore core) async {
  final app = FlowDriver(tester);
  await core.setLegacy(legacy: true);
  await app.connect(core.address);
  await app.logIn();

  await app.waitFor(find.text(_firstDevice));
  expect(find.text(_secondDevice), findsWidgets);
  expect(app.key('active-home'), findsNothing);
}

/// A session stored against an older GI Core survives its upgrade; then
/// homes are selected, switched and revoked, until the session itself is.
///
/// [restart] closes the app and starts it again over the same storage.
Future<void> runUpgradeAndHomesFlow(
  WidgetTester tester,
  FlowCore core, {
  required Future<void> Function() restart,
}) async {
  final app = FlowDriver(tester);
  await runOldCoreFlow(tester, core);

  await core.setLegacy(legacy: false);
  await restart();

  // Restored without a login, now asked which home to show.
  await app.waitFor(app.key('home-choice-$flowFirstHome'));
  expect(app.text((l) => l.loginTitle), findsNothing);
  await app.tap(app.key('home-choice-$flowFirstHome'));
  await app.waitFor(find.text(_firstDevice));
  expect(find.text(_secondDevice), findsNothing);

  await core.setRole(_email, flowSecondHome, 'viewer');
  await app.resume();
  await app.tap(app.key('active-home'));
  await app.tap(app.key('home-choice-$flowSecondHome'));
  await app.waitFor(find.text(_secondDevice));
  expect(find.text(_firstDevice), findsNothing);

  // The choice and the session survive a restart.
  await restart();
  await app.waitFor(find.text(_secondDevice));

  // The selected home is taken away: the other one is shown.
  await core.setRole(_email, flowSecondHome, null);
  await app.resume();
  await app.waitFor(find.text(_firstDevice));
  expect(find.text(_secondDevice), findsNothing);

  await core.setRole(_email, flowFirstHome, null);
  await app.resume();
  await app.waitFor(app.key('homes-refresh'));
  expect(find.text(_firstDevice), findsNothing);

  await core.setRole(_email, flowFirstHome, 'member');
  await app.tap(app.key('homes-refresh'));
  await app.waitFor(find.text(_firstDevice));

  await core.revokeSessions(_email);
  await app.resume();
  await app.waitFor(app.text((l) => l.loginTitle));
  expect(find.text(_firstDevice), findsNothing);
}

/// Two instances, an upgraded and an older one: each keeps its own session,
/// and switching between them needs no login.
Future<void> runInstancesFlow(
  WidgetTester tester,
  FlowCore first,
  FlowCore second,
) async {
  final app = FlowDriver(tester);
  await first.setLegacy(legacy: false);
  await second.setLegacy(legacy: true);
  await app.connect(first.address);
  await app.logIn();
  await app.tap(app.key('home-choice-$flowFirstHome'));
  await app.waitFor(find.text(_firstDevice));

  await app.openInstances();
  await app.tap(app.key('instances-add'));
  await app.connect(second.address);
  await app.logIn();
  // The older instance shows every device and no home.
  await app.waitFor(find.text(_secondDevice));
  expect(app.key('active-home'), findsNothing);

  await app.openInstances();
  await app.tap(find.textContaining(first.address));
  await app.waitFor(app.key('active-home'));
  await app.waitFor(find.text(_firstDevice));
  expect(find.text(_secondDevice), findsNothing);
  expect(app.text((l) => l.loginTitle), findsNothing);
}
