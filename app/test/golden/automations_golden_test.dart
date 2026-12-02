@Tags(['golden'])
library;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/automations/application/automations_notifier.dart';
import 'package:gi_home/src/features/automations/presentation/automations_screen.dart';
import 'package:gi_home/src/features/devices/domain/confirmation_policy.dart';
import 'package:material_ui/material_ui.dart';

import '../support/automation_fixtures.dart';
import '../support/golden.dart';
import '../support/home_access.dart';

class _FakeAutomations extends AutomationsNotifier {
  new({this.rules = const [], this.fail = false});

  final List<Automation> rules;
  final bool fail;

  @override
  Future<List<Automation>> build() async {
    if (fail) throw const ApiFailure.unreachable();
    return rules;
  }
}

/// Automations (plan §4.3, v1.1): the list with every kind of rule, no rules,
/// a failed load, and the confirmation that enabling asks for.
void main() {
  final rules = [
    for (final json in [
      ruleJson(
        id: 'c1',
        enabled: false,
        lastError: 'HEATING_SUSPENDED',
        lastTriggeredAt: '2026-11-18T04:15:00.000Z',
        executions: [
          executionJson(
            id: 'e1',
            status: 'FAILED',
            errorCode: 'HEATING_SUSPENDED',
            startedAt: '2026-11-18T04:15:00.000Z',
          ),
          executionJson(id: 'e2', startedAt: '2026-11-17T20:00:00.000Z'),
        ],
      ),
      ruleJson(
        id: 'c2',
        name:
            'Wyłącz światło w kotłowni po spadku temperatury powrotu '
            'poniżej progu nocnego',
        trigger: {
          'type': 'numeric_threshold',
          'entityId': 'return',
          'operator': 'lt',
          'threshold': 30,
        },
        actions: [
          {'type': 'set_switch', 'entityId': 'light', 'state': false},
        ],
      )..['conditions'] = <Object?>[],
      ruleJson(
        id: 'c3',
        name: 'Przypomnienie wieczorne',
        trigger: {'type': 'time_of_day', 'at': '22:00'},
        actions: [
          {'type': 'notify'},
        ],
      )..['conditions'] = <Object?>[],
    ])
      Automation.fromJson(localJson(json)),
  ];

  List<Override> overrides(_FakeAutomations notifier) => [
    homesOverride(),
    currentUserProvider.overrideWithValue(automationTestUser(UserRole.owner)),
    automationsProvider.overrideWith(() => notifier),
    automationEntityNamesProvider.overrideWith(
      (ref) async => {
        'return': (name: 'Temperatura powrotu', unit: '°C'),
        'light': (name: 'Oświetlenie kotłowni', unit: null),
      },
    ),
    clockProvider.overrideWithValue(() => goldenNow),
  ];

  screenGoldens(
    'Automations: list',
    fileName: 'automations_list',
    screen: AutomationsScreen.new,
    overrides: () => overrides(_FakeAutomations(rules: rules)),
  );

  screenGoldens(
    'Automations: none configured',
    fileName: 'automations_empty',
    screen: AutomationsScreen.new,
    overrides: () => overrides(_FakeAutomations()),
  );

  screenGoldens(
    'Automations: load failed',
    fileName: 'automations_error',
    screen: AutomationsScreen.new,
    overrides: () => overrides(_FakeAutomations(fail: true)),
  );

  screenGoldens(
    'Automations: enabling asks first',
    fileName: 'automations_enable_sheet',
    devices: const [GoldenDevice.smallPhone],
    screen: () => Scaffold(
      body: AutomationEnableSheet(
        name: 'Pompa przy gorącym zasilaniu',
        requirement: ConfirmationPolicy.ofAutomation(enable: true),
      ),
    ),
  );
}
