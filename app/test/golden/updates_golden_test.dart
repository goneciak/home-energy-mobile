@Tags(['golden'])
library;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/settings/application/settings_providers.dart';
import 'package:gi_home/src/features/settings/presentation/updates_card.dart';
import 'package:material_ui/material_ui.dart';

import '../support/golden.dart';

/// The "Aktualizacje" card in Settings (plan section 4.3, v1.1): an update
/// available, up to date, and nothing known.
void main() {
  ApplianceUpdateStatus status({
    bool configured = true,
    bool? available,
    String? lastError,
  }) => ApplianceUpdateStatus.fromJson(
    localJson({
      'configured': configured,
      'lastCheck': available == null
          ? null
          : {
              'checkedAt': '2026-11-18T07:30:00.000Z',
              'channel': 'stable',
              'updateAvailable': available,
              'services': [
                {
                  'service': 'gi-core',
                  'channel': 'stable',
                  'runningVersion': '1.4.0',
                  'availableVersion': available ? '1.5.0' : '1.4.0',
                  'updateAvailable': available,
                },
                {
                  'service': 'gi-ui',
                  'channel': 'stable',
                  'runningVersion': '1.4.0',
                  'availableVersion': available ? '1.5.0' : '1.4.0',
                  'updateAvailable': available,
                },
              ],
            },
      'lastInstall': null,
      'lastError': lastError,
    }),
  );

  List<Override> Function() overrides(ApplianceUpdateStatus value) =>
      () => [applianceUpdateStatusProvider.overrideWith((ref) async => value)];

  Widget card() => Scaffold(body: ListView(children: const [UpdatesCard()]));

  const devices = [GoldenDevice.smallPhone, GoldenDevice.largePhone];

  screenGoldens(
    'Updates: available',
    fileName: 'updates_available',
    devices: devices,
    screen: card,
    overrides: overrides(status(available: true)),
  );

  screenGoldens(
    'Updates: up to date',
    fileName: 'updates_up_to_date',
    devices: devices,
    screen: card,
    overrides: overrides(status(available: false, lastError: 'stare')),
  );

  screenGoldens(
    'Updates: not configured',
    fileName: 'updates_unknown',
    devices: devices,
    screen: card,
    overrides: overrides(status(configured: false)),
  );
}
