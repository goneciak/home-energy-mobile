@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/lifecycle/app_foreground.dart';
import 'package:gi_home/src/core/platform/platform_providers.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/boiler/application/boiler_providers.dart';
import 'package:gi_home/src/features/boiler/presentation/boiler_screen.dart';
import 'package:gi_home/src/features/devices/application/device_repositories.dart';

import '../support/boiler_fixtures.dart';
import '../support/fake_device_source.dart';
import '../support/golden.dart';
import '../support/home_access.dart';

/// The read-only GI Boiler screen (SHADOW): a healthy device, readings that
/// are no longer current, readings that are not there, and a device that is
/// not (or not certainly) only observing.
void main() {
  late FakeDeviceSource devices;
  late FakeBoilerSource boiler;

  void boilerGoldens(
    String description, {
    required String fileName,
    Duration seenAgo = const Duration(seconds: 12),
    Map<String, DeviceEntity?> overrides = const {},
    Map<String, Object?> diagnostics = const {'supervisor_level': 'ok'},
    bool config = true,
  }) => screenGoldens(
    description,
    fileName: fileName,
    screen: () => const BoilerScreen(deviceId: boilerDeviceId),
    prepare: (_) async {
      devices = FakeDeviceSource(
        details: {
          boilerDeviceId: boilerDetail(
            entities: shadowBoilerEntities(
              now: goldenNow,
              seenAgo: seenAgo,
              overrides: overrides,
            ),
          ),
        },
      );
      boiler = FakeBoilerSource(
        result: config
            ? boilerConfig(now: goldenNow, diagnostics: diagnostics)
            : null,
      );
    },
    overrides: () => [
      deviceReadSourceProvider.overrideWithValue(devices),
      boilerReadSourceProvider.overrideWithValue(boiler),
      currentUserProvider.overrideWithValue(
        const CurrentUser(
          id: 'u1',
          email: 'owner@example.com',
          firstName: 'Ola',
          mustChangePassword: false,
          role: UserRole.owner,
        ),
      ),
      homesOverride(),
      appForegroundProvider.overrideWithValue(AppForeground()),
      clockProvider.overrideWithValue(() => goldenNow),
    ],
  );

  boilerGoldens('GI Boiler: normal', fileName: 'boiler_normal');

  boilerGoldens(
    'GI Boiler: stale readings',
    fileName: 'boiler_stale',
    seenAgo: const Duration(minutes: 7),
  );

  boilerGoldens(
    'GI Boiler: unavailable readings',
    fileName: 'boiler_unavailable',
    config: false,
    overrides: {
      for (final key in const [
        'boiler.temp_boiler',
        'boiler.temp_return',
        'boiler.temp_valve',
        'boiler.temp_dhw',
        'boiler.temp_room',
        'boiler.temp_outdoor',
        'weather.forecast_outdoor',
        'shadow.alarm_mask',
        'shadow.state',
        'diag.fuel_estimate_kg',
        'diag.flue_surface_c',
      ])
        key: null,
    },
  );

  boilerGoldens(
    'GI Boiler: not SHADOW, with alarms',
    fileName: 'boiler_warning',
    diagnostics: const {'supervisor_level': 'suspected-outage', 'armed': true},
    overrides: {
      'device.mode': boilerEntity('device.mode', 'ACTIVE', now: goldenNow),
      'shadow.alarm_mask': boilerEntity(
        'shadow.alarm_mask',
        (1 << 1) | (1 << 6),
        now: goldenNow,
      ),
    },
  );
}
