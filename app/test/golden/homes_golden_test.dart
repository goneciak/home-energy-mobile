@Tags(['golden'])
library;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/presentation/home_gate_screens.dart';
import 'package:gi_home/src/features/homes/presentation/home_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../support/golden.dart';
import '../support/home_access.dart';
import '../support/home_fixtures.dart';

/// A command is being waited for.
class _Busy extends CommandGuard {
  @override
  CommandGuardState build() => (pending: 1, abandoned: 0);
}

/// Homes: the choice after sign-in, no access, the active home and the
/// switcher, free and blocked by a command.
void main() {
  List<Override> withHomes(HomeContext homes, {bool busy = false}) => [
    homesOverride(homes),
    if (busy) commandGuardProvider.overrideWith(_Busy.new),
  ];

  screenGoldens(
    'Homes: selection',
    fileName: 'homes_selection',
    screen: HomeSelectionScreen.new,
    overrides: () => withHomes(const HomeContext.needsSelection(sampleHomes)),
  );

  screenGoldens(
    'Homes: no home',
    fileName: 'homes_none',
    screen: NoHomeScreen.new,
    overrides: () => withHomes(const HomeContext.noHome()),
  );

  screenGoldens(
    'Homes: active home',
    fileName: 'homes_active',
    screen: () => const Scaffold(body: ActiveHomeTile()),
    overrides: () =>
        withHomes(HomeContext.active(sampleHomes.first, sampleHomes)),
  );

  for (final busy in [false, true]) {
    screenGoldens(
      'Homes: switcher${busy ? ' blocked by a command' : ''}',
      fileName: busy ? 'homes_switcher_blocked' : 'homes_switcher',
      screen: () => const Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: HomePickerSheet(),
        ),
      ),
      overrides: () => withHomes(
        HomeContext.active(sampleHomes.first, sampleHomes),
        busy: busy,
      ),
    );
  }
}
