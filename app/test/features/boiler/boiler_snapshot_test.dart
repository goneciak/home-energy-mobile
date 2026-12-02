import 'package:flutter_test/flutter_test.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/boiler/domain/boiler_snapshot.dart';

import '../../support/boiler_fixtures.dart';

BoilerSnapshot snapshot({
  Map<String, DeviceEntity?> overrides = const {},
  BoilerConfig? config,
  Duration seenAgo = const Duration(seconds: 12),
  DateTime? now,
}) => BoilerSnapshot.build(
  detail: boilerDetail(
    entities: shadowBoilerEntities(seenAgo: seenAgo, overrides: overrides),
  ),
  config: config,
  now: now ?? boilerNow,
);

DeviceEntity entity(
  String key,
  Object? value, {
  Duration? seenAgo = const Duration(seconds: 12),
  bool availability = true,
  bool enabled = true,
}) => boilerEntity(
  key,
  value,
  seenAgo: seenAgo,
  availability: availability,
  enabled: enabled,
);

void main() {
  group('a healthy SHADOW boiler', () {
    final view = snapshot(config: boilerConfig());

    test('is plain observation', () {
      expect(view.deviceName, 'GI Boiler');
      expect(view.mode, 'SHADOW');
      expect(view.warnings, isEmpty);
      expect(view.hasWarning, isFalse);
    });

    test('measured temperatures carry their value and origin', () {
      expect(view.boiler.value, 62.5);
      expect(view.boiler.origin, BoilerOrigin.measured);
      expect(view.boiler.isCurrent, isTrue);
      expect(view.returnPipe.value, 48.0);
      expect(view.valve.value, 45.5);
      expect(view.dhw.value, 51.0);
      expect(view.room.value, 21.5);
      expect(view.outdoor.value, 4.5);
      expect(view.hasNoCurrentTemperature, isFalse);
    });

    test('setpoint and forecast come from the contract', () {
      expect(view.roomSetpoint, 22.0);
      expect(view.forecastOutdoor.value, 3.5);
      expect(view.effectiveSetpoint.value, 65.0);
      expect(view.weatherSupplyTarget.value, 38.0);
    });

    test('computed values are commands, not outputs', () {
      expect(view.state, 'WORKING');
      expect(view.powerDemand.value, 40.0);
      expect(view.feeder, BoilerCommand.requested);
      expect(view.fan, BoilerCommand.requested);
      expect(view.pumpCo, BoilerCommand.requested);
      expect(view.pumpDhw, BoilerCommand.notRequested);
      expect(view.valveCommand, 'hold');
    });

    test('diagnostics', () {
      expect(view.supervisorLevel, 'ok');
      expect(view.feederTemperature.value, 35.0);
      expect(view.flueTemperature.value, 120.0);
      expect(view.flueIsGas, isFalse);
      expect(view.fuelEstimateKg.value, 180.0);
      expect(view.configOnline, isTrue);
      expect(view.revision, 12);
      expect(
        view.newestReading,
        boilerNow.subtract(const Duration(seconds: 12)),
      );
    });

    test('no alarms is a known clear mask', () {
      expect(view.alarms.known, isTrue);
      expect(view.alarms.isClear, isTrue);
      expect(view.alarms.active, isEmpty);
    });
  });

  group('freshness', () {
    test('a reading just inside two minutes is current', () {
      final view = snapshot(seenAgo: const Duration(minutes: 2));

      expect(view.boiler.isCurrent, isTrue);
    });

    test('an older reading is stale: no value, never zero', () {
      final view = snapshot(seenAgo: const Duration(minutes: 2, seconds: 1));

      expect(view.boiler.state, BoilerReadingState.stale);
      expect(view.boiler.value, isNull);
      expect(view.boiler.lastSeenAt, isNotNull);
      expect(view.hasNoCurrentTemperature, isTrue);
      expect(view.state, isNull);
      expect(view.feeder, BoilerCommand.unknown);
      expect(view.alarms.known, isFalse);
      expect(view.roomSetpoint, isNull);
    });

    test('a missing entity is unavailable', () {
      final view = snapshot(overrides: {'boiler.temp_boiler': null});

      expect(view.boiler, BoilerReading.missing);
      expect(view.boiler.value, isNull);
      expect(view.boiler.lastSeenAt, isNull);
    });

    test('an entity that reports itself unavailable has no value', () {
      final view = snapshot(
        overrides: {
          'boiler.temp_boiler': entity(
            'boiler.temp_boiler',
            55.0,
            availability: false,
          ),
        },
      );

      expect(view.boiler.state, BoilerReadingState.unavailable);
      expect(view.boiler.value, isNull);
    });

    test('a non-numeric or never seen value is unavailable', () {
      final text = snapshot(
        overrides: {'boiler.temp_boiler': entity('boiler.temp_boiler', 'hot')},
      );
      final unseen = snapshot(
        overrides: {
          'boiler.temp_boiler': entity(
            'boiler.temp_boiler',
            55.0,
            seenAgo: null,
          ),
        },
      );
      final nan = snapshot(
        overrides: {
          'boiler.temp_boiler': entity('boiler.temp_boiler', double.nan),
        },
      );

      expect(text.boiler.state, BoilerReadingState.unavailable);
      expect(unseen.boiler.state, BoilerReadingState.unavailable);
      expect(nan.boiler.state, BoilerReadingState.unavailable);
    });

    test('a disabled entity is ignored', () {
      final view = snapshot(
        overrides: {
          'boiler.temp_boiler': entity(
            'boiler.temp_boiler',
            55.0,
            enabled: false,
          ),
        },
      );

      expect(view.boiler, BoilerReading.missing);
    });

    test('a stale setpoint is not shown', () {
      final view = snapshot(
        config: boilerConfig(appliedAgo: const Duration(minutes: 3)),
      );

      expect(view.roomSetpoint, isNull);
    });

    test('a missing setpoint or configuration shows none', () {
      expect(snapshot().roomSetpoint, isNull);
      expect(snapshot().configOnline, isNull);
      expect(snapshot().revision, isNull);
      expect(
        snapshot(config: boilerConfig(roomSetpoint: null)).roomSetpoint,
        isNull,
      );
    });
  });

  group('origin follows the prefix alone', () {
    test('a simulated temperature is marked simulated', () {
      final view = snapshot(
        overrides: {
          'boiler.temp_boiler': null,
          'sim.temp_boiler': entity('sim.temp_boiler', 70.0),
        },
      );

      expect(view.boiler.origin, BoilerOrigin.simulated);
      expect(view.boiler.value, 70.0);
    });

    test('a computed temperature is marked computed', () {
      final view = snapshot(
        overrides: {
          'boiler.temp_dhw': null,
          'shadow.temp_dhw': entity('shadow.temp_dhw', 44.0),
        },
      );

      expect(view.dhw.origin, BoilerOrigin.computed);
    });

    test('the most recently seen source wins after a change of source', () {
      final view = snapshot(
        overrides: {
          'boiler.temp_boiler': entity(
            'boiler.temp_boiler',
            55.0,
            seenAgo: const Duration(minutes: 30),
          ),
          'sim.temp_boiler': entity('sim.temp_boiler', 71.0),
          'shadow.temp_boiler': entity(
            'shadow.temp_boiler',
            72.0,
            seenAgo: const Duration(minutes: 1),
          ),
        },
      );

      expect(view.boiler.origin, BoilerOrigin.simulated);
      expect(view.boiler.value, 71.0);
    });

    test(
      'a current reading beats a newer one that is stale or unavailable',
      () {
        final view = snapshot(
          overrides: {
            'sim.temp_boiler': entity(
              'sim.temp_boiler',
              71.0,
              availability: false,
            ),
            'shadow.temp_boiler': entity(
              'shadow.temp_boiler',
              72.0,
              seenAgo: const Duration(minutes: 5),
            ),
          },
        );

        expect(view.boiler.origin, BoilerOrigin.measured);
        expect(view.boiler.value, 62.5);
      },
    );

    test('a candidate without a time never replaces a seen one', () {
      final view = snapshot(
        overrides: {
          'sim.temp_boiler': entity('sim.temp_boiler', 71.0, seenAgo: null),
        },
      );

      expect(view.boiler.origin, BoilerOrigin.measured);
    });

    test('a seen candidate replaces one without a time', () {
      final view = snapshot(
        overrides: {
          'boiler.temp_boiler': entity(
            'boiler.temp_boiler',
            55.0,
            seenAgo: null,
          ),
          'sim.temp_boiler': entity('sim.temp_boiler', 71.0),
        },
      );

      expect(view.boiler.origin, BoilerOrigin.simulated);
    });
  });

  group('mode and warnings', () {
    test('a missing mode is not confirmed', () {
      final view = snapshot(overrides: {'device.mode': null});

      expect(view.mode, isNull);
      expect(view.warnings, [BoilerWarning.modeUnknown]);
    });

    test('a stale mode is not confirmed', () {
      final view = snapshot(
        overrides: {
          'device.mode': entity(
            'device.mode',
            'SHADOW',
            seenAgo: const Duration(minutes: 5),
          ),
        },
      );

      expect(view.warnings, [BoilerWarning.modeUnknown]);
    });

    test('a mode other than SHADOW warns (case-insensitive)', () {
      final active = snapshot(
        overrides: {'device.mode': entity('device.mode', 'ACTIVE')},
      );
      final lower = snapshot(
        overrides: {'device.mode': entity('device.mode', ' shadow ')},
      );

      expect(active.mode, 'ACTIVE');
      expect(active.warnings, [BoilerWarning.modeNotShadow]);
      expect(lower.warnings, isEmpty);
    });

    test('a configuration that names another mode warns too', () {
      final view = snapshot(config: boilerConfig(mode: 'ACTIVE'));

      expect(view.warnings, [BoilerWarning.modeNotShadow]);
    });

    test('an armed device warns, from the configuration or the entity', () {
      final fromConfig = snapshot(
        config: boilerConfig(diagnostics: {'armed': true}),
      );
      final fromEntity = snapshot(
        overrides: {'diag.armed': entity('diag.armed', 1)},
      );
      final text = snapshot(
        overrides: {'diag.armed': entity('diag.armed', 'True')},
      );
      final clear = snapshot(
        config: boilerConfig(diagnostics: {'armed': false}),
        overrides: {'diag.armed': entity('diag.armed', false)},
      );
      final stale = snapshot(
        overrides: {
          'diag.armed': entity(
            'diag.armed',
            true,
            seenAgo: const Duration(minutes: 9),
          ),
        },
      );
      final odd = snapshot(
        overrides: {'diag.armed': entity('diag.armed', 'maybe')},
      );

      expect(fromConfig.warnings, [BoilerWarning.armed]);
      expect(fromEntity.warnings, [BoilerWarning.armed]);
      expect(text.warnings, [BoilerWarning.armed]);
      expect(clear.warnings, isEmpty);
      expect(stale.warnings, [BoilerWarning.armed]);
      expect(odd.warnings, isEmpty);
    });

    test('an armed flag of a disabled entity still warns', () {
      final disabled = snapshot(
        overrides: {
          'diag.armed': boilerEntity('diag.armed', 1, enabled: false),
        },
      );

      expect(disabled.warnings, [BoilerWarning.armed]);
    });

    test('an armed flag that went stale or unavailable still warns', () {
      final gone = snapshot(
        overrides: {
          'diag.armed': entity('diag.armed', true, availability: false),
        },
      );
      expect(gone.warnings, [BoilerWarning.armed]);
    });

    test('an actuator state other than unavailable warns', () {
      final view = snapshot(
        overrides: {
          'device.actuator_state': entity('device.actuator_state', 'on'),
        },
      );
      final absent = snapshot(overrides: {'device.actuator_state': null});

      expect(view.warnings, [BoilerWarning.actuatorState]);
      expect(absent.warnings, isEmpty);
    });
  });

  group('alarm mask', () {
    BoilerAlarms alarms(Object? mask) => snapshot(
      overrides: {'shadow.alarm_mask': entity('shadow.alarm_mask', mask)},
    ).alarms;

    test(
      'falls back to diag.alarm_mask when the shadow one is not current',
      () {
        BoilerAlarms read(DeviceEntity? shadow, DeviceEntity? diag) => snapshot(
          overrides: {'shadow.alarm_mask': shadow, 'diag.alarm_mask': diag},
        ).alarms;
        final old = boilerEntity(
          'shadow.alarm_mask',
          2,
          seenAgo: const Duration(minutes: 7),
        );
        final oldDiag = boilerEntity(
          'diag.alarm_mask',
          128,
          seenAgo: const Duration(minutes: 7),
        );

        expect(read(null, entity('diag.alarm_mask', 128)).active, [
          BoilerAlarm.combustionOutage,
        ]);
        expect(read(old, entity('diag.alarm_mask', 128)).mask, 128);
        expect(
          read(
            entity('shadow.alarm_mask', 0),
            entity('diag.alarm_mask', 128),
          ).mask,
          0,
        );
        expect(read(old, oldDiag), BoilerAlarms.unavailable);
        expect(read(null, null), BoilerAlarms.unavailable);
      },
    );

    test('decodes every known bit', () {
      for (final alarm in BoilerAlarm.values) {
        expect(alarms(1 << alarm.bit).active, [alarm]);
      }
      expect(alarms(0x103).active, [
        BoilerAlarm.boilerSensor,
        BoilerAlarm.overheat,
        BoilerAlarm.hardOverheat,
      ]);
      expect(alarms(2).isClear, isFalse);
    });

    test('keeps bits it does not know', () {
      final decoded = alarms((1 << 9) | 1);

      expect(decoded.active, [BoilerAlarm.boilerSensor]);
      expect(decoded.unknownBits, [9]);
      expect(decoded.isClear, isFalse);
      expect(BoilerAlarm.ofBit(40), isNull);
    });

    test('a value that is not a mask is unavailable, not clear', () {
      for (final bad in [-1, 1.5, 4294967296.0]) {
        final decoded = alarms(bad);

        expect(decoded.known, isFalse, reason: '$bad');
        expect(decoded.isClear, isFalse, reason: '$bad');
        expect(decoded.active, isEmpty);
      }
      expect(BoilerAlarms.decode(null), BoilerAlarms.unavailable);
    });
  });

  group('flue sensor', () {
    test('a gas thermocouple is named as such', () {
      final view = snapshot(
        overrides: {
          'diag.flue_surface_c': null,
          'diag.flue_gas_c': entity('diag.flue_gas_c', 180.0),
        },
      );

      expect(view.flueIsGas, isTrue);
      expect(view.flueTemperature.value, 180.0);
    });

    test('the newer of the two names wins', () {
      final view = snapshot(
        overrides: {
          'diag.flue_gas_c': entity(
            'diag.flue_gas_c',
            180.0,
            seenAgo: const Duration(seconds: 90),
          ),
        },
      );

      expect(view.flueIsGas, isFalse);
      expect(view.flueTemperature.value, 120.0);
    });

    test('no flue sensor is unavailable', () {
      final view = snapshot(overrides: {'diag.flue_surface_c': null});

      expect(view.flueTemperature, BoilerReading.missing);
      expect(view.flueIsGas, isFalse);
    });
  });

  group('commands', () {
    test('numbers and odd values', () {
      final view = snapshot(
        overrides: {
          'shadow.feeder_cmd': entity('shadow.feeder_cmd', 1),
          'shadow.fan_cmd': entity('shadow.fan_cmd', 0),
          'shadow.pump_co_cmd': entity('shadow.pump_co_cmd', 'yes'),
          'shadow.pump_dhw_cmd': null,
        },
      );

      expect(view.feeder, BoilerCommand.requested);
      expect(view.fan, BoilerCommand.notRequested);
      expect(view.pumpCo, BoilerCommand.unknown);
      expect(view.pumpDhw, BoilerCommand.unknown);
    });

    test('a number is not text', () {
      final view = snapshot(
        overrides: {'shadow.state': entity('shadow.state', 4)},
      );

      expect(view.state, isNull);
    });
  });

  test('a device without entities has nothing current', () {
    final view = BoilerSnapshot.build(
      detail: boilerDetail(entities: const []),
      now: boilerNow,
    );

    expect(view.newestReading, isNull);
    expect(view.hasNoCurrentTemperature, isTrue);
    expect(view.warnings, [BoilerWarning.modeUnknown]);
  });

  test('readings compare by value', () {
    const a = BoilerReading(state: BoilerReadingState.current, value: 1);
    const b = BoilerReading(state: BoilerReadingState.current, value: 1);

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(BoilerReading.missing));
  });
}
