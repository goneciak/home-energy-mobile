import 'package:flutter_test/flutter_test.dart';
import 'package:gi_home/src/features/homes/application/command_guard.dart';
import 'package:gi_home/src/features/homes/domain/home_context.dart';
import 'package:gi_home/src/features/homes/presentation/home_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/home_access.dart';
import '../../support/home_fixtures.dart';
import '../../support/test_app.dart';

class _Busy extends CommandGuard {
  @override
  CommandGuardState build() => (pending: 1, abandoned: 0);
}

void main() {
  for (final busy in [false, true]) {
    testWidgets('the home can be changed only without a command in flight: '
        'busy $busy', (tester) async {
      await tester.pumpWidget(
        testScreen(
          const Scaffold(body: ActiveHomeTile()),
          overrides: [
            homesOverride(HomeContext.active(sampleHomes.first, sampleHomes)),
            if (busy) commandGuardProvider.overrideWith(_Busy.new),
          ],
        ),
      );
      await tester.tap(find.byKey(const ValueKey('active-home')));
      await tester.pumpAndSettle();

      final other = tester.widget<ListTile>(
        find.byKey(const ValueKey('home-choice-home-2')),
      );
      expect(other.enabled, !busy);
      expect(
        find.byKey(const ValueKey('home-switch-blocked')),
        busy ? findsOneWidget : findsNothing,
      );
    });
  }
}
