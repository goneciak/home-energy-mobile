import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/automations/presentation/automations_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/automation_fixtures.dart';
import '../../support/test_app.dart';

void main() {
  late AutomationsCore core;
  late GiCoreClient client;

  Future<void> pumpScreen(
    WidgetTester tester, {
    UserRole role = UserRole.owner,
    List<Map<String, Object?>>? rules,
  }) async {
    core = AutomationsCore(
      rules ??
          [
            ruleJson(
              id: 'c1',
              enabled: false,
              lastError: 'HEATING_SUSPENDED',
              lastTriggeredAt: '2026-11-18T06:00:00.000Z',
              executions: [
                executionJson(id: 'e1'),
                executionJson(
                  id: 'e2',
                  status: 'FAILED',
                  errorCode: 'HEATING_SUSPENDED',
                ),
              ],
            ),
            ruleJson(id: 'c2', name: 'Druga'),
          ],
    );
    client = (await tester.runAsync(core.client))!;
    addTearDown(client.close);
    await tester.pumpWidget(
      testScreen(
        const AutomationsScreen(),
        overrides: core.overrides(client, role),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<void> tapDelete(WidgetTester tester, String id) async {
    final button = find.byKey(ValueKey('automation-delete-$id'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Finder switchOf(String id) => find.byKey(ValueKey('automation-switch-$id'));

  testWidgets('lists the rules in plain language, with last run and error', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Automatyzacje'), findsOneWidget);
    expect(find.text('Pompa przy gorącym zasilaniu'), findsOneWidget);
    expect(find.text('Druga'), findsOneWidget);
    expect(find.byKey(const ValueKey('automation-text-c1')), findsOneWidget);
    expect(
      find.textContaining('Gdy supply będzie co najmniej 60'),
      findsWidgets,
    );
    expect(find.text('Wyłączona'), findsOneWidget);
    expect(find.text('Włączona'), findsOneWidget);
    expect(find.textContaining('Ostatnie uruchomienie:'), findsWidgets);
    expect(
      find.text('Ostatnie uruchomienie: Jeszcze nie uruchomiono'),
      findsOne,
    );
    expect(
      find.text(
        'Wymaga uwagi: Ogrzewanie jest wstrzymane, włączenie zostało '
        'zablokowane.',
      ),
      findsOneWidget,
    );
    expect(find.text('Kod: HEATING_SUSPENDED'), findsOneWidget);
    // A success is only "sent", a failure has its reason.
    expect(find.textContaining('Polecenie wysłane'), findsOneWidget);
    expect(find.textContaining('Nie wykonano:'), findsOneWidget);
    expect(find.text('Historia wykonań'), findsNWidgets(2));
    expect(
      find.text('Nie odnotowano jeszcze żadnych wykonań.'),
      findsOneWidget,
    );
  });

  testWidgets('no rules: the empty text, no creation', (tester) async {
    await pumpScreen(tester, rules: []);

    expect(
      find.text(
        'Nie skonfigurowano jeszcze żadnych automatyzacji. Reguły tworzy się '
        'w panelu webowym.',
      ),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('a failed load shows the error and retries', (tester) async {
    core = AutomationsCore([ruleJson(id: 'c1')])..listFailure = true;
    client = (await tester.runAsync(core.client))!;
    addTearDown(client.close);
    await tester.pumpWidget(
      testScreen(
        const AutomationsScreen(),
        overrides: core.overrides(client, UserRole.owner),
      ),
    );
    await settle(tester);

    expect(find.text('Nie udało się wczytać automatyzacji.'), findsOneWidget);

    core.listFailure = false;
    await tester.tap(find.text('Spróbuj ponownie'));
    await settle(tester);

    expect(find.text('Pompa przy gorącym zasilaniu'), findsOneWidget);
  });

  testWidgets('a USER sees no rules and nothing is requested', (tester) async {
    await pumpScreen(tester, role: UserRole.user);

    expect(
      find.text('Automatyzacjami zarządzają tylko właściciel i administrator.'),
      findsOneWidget,
    );
    expect(find.byType(Switch), findsNothing);
    expect(core.adapter.requests, isEmpty);
  });

  testWidgets('enabling asks first, naming every consequence; cancel sends '
      'nothing', (tester) async {
    await pumpScreen(tester);

    await tester.tap(switchOf('c1'));
    await tester.pumpAndSettle();

    expect(
      find.text('Włączyć automatyzację „Pompa przy gorącym zasilaniu”?'),
      findsOneWidget,
    );
    expect(find.textContaining('sama przełącza przekaźniki'), findsOneWidget);
    expect(find.textContaining('nie potwierdza fizycznego'), findsOneWidget);
    expect(find.textContaining('urządzenia GI Edge'), findsOneWidget);
    expect(
      find.textContaining('Wstrzymane ogrzewanie blokuje'),
      findsOneWidget,
    );

    await tester.tap(find.text('Anuluj'));
    await settle(tester);

    expect(
      core.adapter.requestedRoutes.where((r) => r.startsWith('PATCH')),
      isEmpty,
    );
    expect(tester.widget<Switch>(switchOf('c1')).value, isFalse);
  });

  testWidgets('confirming enables it only once the server answered', (
    tester,
  ) async {
    await pumpScreen(tester);
    core.hold = Completer<void>();

    await tester.tap(switchOf('c1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('automation-enable-confirm')));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    // In flight: a progress indicator instead of the switch, and the rule
    // still shows the old state.
    expect(find.byKey(const ValueKey('automation-pending')), findsOneWidget);
    expect(switchOf('c1'), findsNothing);
    expect(find.text('Wyłączona'), findsOneWidget);

    core.hold!.complete();
    await settle(tester);

    expect(tester.widget<Switch>(switchOf('c1')).value, isTrue);
    expect(find.text('Automatyzacja włączona'), findsOneWidget);
    // The server cleared the error; the history is kept.
    expect(find.textContaining('Wymaga uwagi'), findsNothing);
    expect(find.textContaining('Polecenie wysłane'), findsOneWidget);
  });

  testWidgets('disabling needs no confirmation but waits for the server', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(switchOf('c2'));
    await settle(tester);

    expect(find.textContaining('Włączyć automatyzację'), findsNothing);
    expect(tester.widget<Switch>(switchOf('c2')).value, isFalse);
    expect(find.text('Automatyzacja wyłączona'), findsOneWidget);
  });

  testWidgets('a failed update keeps the state and says so', (tester) async {
    await pumpScreen(tester);
    core.writeFailure = (500, 'HTTP_500');

    await tester.tap(switchOf('c2'));
    await settle(tester);

    expect(tester.widget<Switch>(switchOf('c2')).value, isTrue);
    expect(
      find.text('Nie udało się zaktualizować automatyzacji'),
      findsOneWidget,
    );
  });

  testWidgets('a rule that is already gone refreshes the list', (tester) async {
    await pumpScreen(tester);
    core
      ..writeFailure = (404, 'AUTOMATION_NOT_FOUND')
      ..rules.removeWhere((r) => r['id'] == 'c2');

    await tester.tap(switchOf('c2'));
    await settle(tester);

    expect(find.text('Druga'), findsNothing);
    expect(
      find.text(
        'Tej automatyzacji nie ma już na urządzeniu. Lista została odświeżona.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('delete asks, warns it is irreversible, then removes', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tapDelete(tester, 'c2');

    expect(find.text('Usunąć tę automatyzację?'), findsOneWidget);
    expect(
      find.textContaining('Tej operacji nie można cofnąć.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Anuluj'));
    await settle(tester);
    expect(
      core.adapter.requestedRoutes.where((r) => r.startsWith('DELETE')),
      isEmpty,
    );

    await tapDelete(tester, 'c2');
    await tester.tap(find.byKey(const ValueKey('automation-delete-confirm')));
    await settle(tester);

    expect(find.text('Druga'), findsNothing);
    expect(find.text('Automatyzacja usunięta'), findsOneWidget);
  });

  testWidgets('a failed delete keeps the rule', (tester) async {
    await pumpScreen(tester);
    core.writeFailure = (500, 'HTTP_500');

    await tapDelete(tester, 'c2');
    await tester.tap(find.byKey(const ValueKey('automation-delete-confirm')));
    await settle(tester);

    expect(find.text('Druga'), findsOneWidget);
    expect(find.text('Nie udało się usunąć automatyzacji'), findsOneWidget);
  });

  testWidgets('the switch is named with the rule and its state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(tester);

    expect(
      tester.getSemantics(switchOf('c2')).label,
      contains('Automatyzacja Druga, włączona'),
    );
    expect(
      tester.getSemantics(switchOf('c1')).label,
      contains('Automatyzacja Pompa przy gorącym zasilaniu, wyłączona'),
    );
    handle.dispose();
  });
}
