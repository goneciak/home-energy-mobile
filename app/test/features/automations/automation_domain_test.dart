import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/l10n/app_localizations_en.dart';
import 'package:gi_home/l10n/app_localizations_pl.dart';
import 'package:gi_home/src/features/automations/domain/automation_describer.dart';
import 'package:gi_home/src/features/devices/domain/confirmation_policy.dart';

import '../../support/automation_fixtures.dart';

Automation rule(Map<String, Object?> json) => Automation.fromJson(json);

void main() {
  final pl = AppLocalizationsPl();
  final en = AppLocalizationsEn();

  EntityInfo? lookup(String id) => switch (id) {
    'sup' => (name: 'Temperatura zasilania', unit: '°C'),
    'pump' => (name: 'Pompa', unit: null),
    _ => null,
  };

  group('describeAutomation', () {
    test('a threshold rule with a condition and an action, in Polish', () {
      final text = describeAutomation(
        pl,
        rule(ruleJson(id: 'c1')),
        lookup: lookup,
      );

      expect(
        text,
        'Gdy supply będzie co najmniej 60, jeśli pompa obiegowa jest '
        'wyłączone, wtedy włącz pompa obiegowa.',
      );
    });

    test('names entities and adds their unit', () {
      final text = describeAutomation(
        pl,
        rule(
          ruleJson(
            id: 'c1',
            trigger: {
              'type': 'numeric_threshold',
              'entityId': 'sup',
              'operator': 'lt',
              'threshold': 30.5,
            },
            actions: [
              {'type': 'set_switch', 'entityId': 'pump', 'state': false},
            ],
          )..['conditions'] = <Object?>[],
        ),
        lookup: lookup,
      );

      expect(
        text,
        'Gdy Temperatura zasilania będzie poniżej 30.5 °C, wtedy wyłącz Pompa.',
      );
    });

    test('an entity the app does not know is not guessed', () {
      final text = describeAutomation(
        pl,
        rule(
          ruleJson(
            id: 'c1',
            trigger: {'type': 'entity_value_changed', 'entityId': 'x'},
          )..['conditions'] = <Object?>[],
        ),
      );

      expect(text, contains('nieznany element'));
    });

    test('the same rule in English', () {
      final text = describeAutomation(en, rule(ruleJson(id: 'c1')));

      expect(text, startsWith('When supply is at least 60, if'));
      expect(text, endsWith('then switch on circulation pump.'));
    });

    test('an unknown trigger, condition or action is a custom rule', () {
      for (final json in [
        ruleJson(id: 'c1', trigger: {'type': 'time_of_day', 'at': '22:00'}),
        ruleJson(
          id: 'c1',
          actions: [
            {'type': 'notify'},
          ],
        ),
        ruleJson(id: 'c1')
          ..['conditions'] = [
            {'type': 'mystery'},
          ],
        ruleJson(id: 'c1', actions: <Object?>[]),
      ]) {
        expect(
          describeAutomation(pl, rule(json)),
          'Reguła niestandardowa. Jej szczegóły są w panelu webowym.',
        );
      }
    });
  });

  group('automationErrorText', () {
    test('known codes get their own wording, never a bare code', () {
      expect(
        automationErrorText(pl, 'HEATING_SUSPENDED'),
        'Ogrzewanie jest wstrzymane, włączenie zostało zablokowane.',
      );
      expect(
        automationErrorText(pl, 'AUTOMATION_ENTITY_NOT_FOUND'),
        contains('nie ma na urządzeniu'),
      );
      expect(
        automationErrorText(pl, 'AUTOMATION_EXECUTION_FAILED'),
        contains('akcji reguły'),
      );
      expect(
        automationErrorText(pl, 'ESPHOME_COMMAND_TIMEOUT'),
        contains('Urządzenie'),
      );
      expect(automationErrorText(pl, 'WHATEVER'), contains('błędem'));
      expect(
        automationErrorText(en, 'HEATING_SUSPENDED'),
        contains('suspended'),
      );
    });
  });

  group('ConfirmationPolicy for automations', () {
    test('enabling asks with a sheet naming every consequence', () {
      final requirement = ConfirmationPolicy.ofAutomation(enable: true);

      expect(requirement.kind, ConfirmationKind.sheet);
      expect(requirement.consequences, [
        Consequence.automationSwitchesRelays,
        Consequence.commandNotPhysicallyVerified,
        Consequence.automationDryRunDiffers,
        Consequence.automationSuspendedBlocksOn,
      ]);
    });

    test('disabling is the safe direction: no confirmation', () {
      expect(
        ConfirmationPolicy.ofAutomation(enable: false),
        ConfirmationRequirement.none,
      );
    });
  });
}
