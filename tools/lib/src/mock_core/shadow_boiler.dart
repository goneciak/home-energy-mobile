/// A synthetic GI Boiler in SHADOW mode for `tools/mock_core`
/// (`--shadow-boiler`): details, list item and `boiler/config`, shaped like
/// the real responses (entities named as the firmware publishes them, the
/// configuration as `boiler-config.service.ts` builds it). Everything is made
/// up; nothing is recorded from a device.
abstract final class ShadowBoiler {
  static const id = 'b0b0b0b0-0000-4000-8000-0000000000b1';
  static const name = 'GI Boiler (obserwacja)';

  /// The readings of a healthy device: key -> (value, unit).
  static const readings = <String, (Object, String?)>{
    'boiler.temp_boiler': (62.5, '°C'),
    'boiler.temp_return': (48.0, '°C'),
    'boiler.temp_valve': (45.5, '°C'),
    'boiler.temp_dhw': (51.0, '°C'),
    'boiler.temp_room': (21.5, '°C'),
    'boiler.temp_outdoor': (4.5, '°C'),
    'device.mode': ('SHADOW', null),
    'device.actuator_state': ('unavailable', null),
    'shadow.setpoint_effective': (65.0, '°C'),
    'shadow.state': ('WORKING', null),
    'shadow.power_demand': (40.0, '%'),
    'shadow.feeder_cmd': (true, null),
    'shadow.fan_cmd': (true, null),
    'shadow.pump_co_cmd': (true, null),
    'shadow.pump_dhw_cmd': (false, null),
    'shadow.valve_cmd': ('hold', null),
    'shadow.alarm_mask': (0, null),
    'shadow.weather_supply_target': (38.0, '°C'),
    'weather.forecast_outdoor': (3.5, '°C'),
    'config.revision': (12, null),
    'diag.supervisor_level': ('ok', null),
    'diag.feeder_temp_c': (35.0, 'C'),
    'diag.flue_surface_c': (120.0, 'C'),
    'diag.fuel_estimate_kg': (180.0, 'kg'),
  };

  /// `GET /devices/:id`, built on [template] (a recorded detail of a device
  /// without entities) with every reading seen at [now].
  static Map<String, Object?> detail(
    Map<String, Object?> template,
    DateTime now,
  ) => {
    ...template,
    'id': id,
    'name': name,
    'roomId': null,
    'status': 'online',
    'connectivityState': 'ONLINE',
    'communicationMode': 'GI_EDGE_V1',
    'heatingRelayEntityId': null,
    'controlTemperatureEntityId': null,
    'lastSeenAt': now.toUtc().toIso8601String(),
    'entities': [
      for (final MapEntry(:key, :value) in readings.entries)
        {
          'id': 'boiler-${key.replaceAll(RegExp('[._]'), '-')}',
          'displayName': key,
          'sourceName': key,
          'domain': value.$1 is bool
              ? 'binary_sensor'
              : value.$1 is String
              ? 'text_sensor'
              : 'sensor',
          'deviceClass': value.$2 == '°C' ? 'temperature' : null,
          'value': value.$1,
          'unit': value.$2,
          'readable': true,
          'writable': false,
          'availability': true,
          'lastSeenAt': now.toUtc().toIso8601String(),
          'assignedFunction': null,
          'assignedRole': null,
          'enabled': true,
        },
    ],
  };

  /// The list item: [template] is a recorded list item.
  static Map<String, Object?> listItem(
    Map<String, Object?> template,
    DateTime now,
  ) => {
    ...template,
    'id': id,
    'name': name,
    'roomId': null,
    'status': 'ONLINE',
    'connectivityState': 'ONLINE',
    'communicationMode': 'GI_EDGE_V1',
    'heatingRelayEntityId': null,
    'controlTemperatureEntityId': null,
    'lastSeenAt': now.toUtc().toIso8601String(),
    'activeFaultCount': 0,
    'currentState': null,
  };

  /// `GET /devices/:id/boiler/config` of this device.
  static Map<String, Object?> config(String homeId, DateTime now) {
    final at = now.toUtc().toIso8601String();
    return {
      'deviceId': id,
      'homeId': homeId,
      'supported': true,
      'mode': 'SHADOW',
      'notice':
          'TRYB OBSERWACJI — kotłem steruje dotychczasowy sterownik. '
          'Zmiany nastaw wpływają wyłącznie na symulowane decyzje regulatora.',
      'revision': 12,
      'syncedAt': at,
      'deviceOnline': true,
      'strategy': {
        'active': null,
        'requested': null,
        'available': <Object?>[
          {
            'id': 'WEATHER_CURVE',
            'weatherMode': 0,
            'label': 'Krzywa grzewcza (pogodowa)',
            'description':
                'Temperatura zasilania wyliczana z temperatury zewnętrznej, '
                'z ograniczoną korektą pokojową i ograniczonym '
                'wyprzedzaniem wg prognozy.',
            'requires': <Object?>[
              'curveSlope',
              'curveExponent',
              'minSupply',
              'maxSupply',
            ],
          },
          {
            'id': 'FIXED_SUPPLY',
            'weatherMode': 1,
            'label': 'Stała temperatura zasilania',
            'description':
                'Regulator utrzymuje stałą temperaturę zasilania '
                'niezależnie od pogody.',
            'requires': <Object?>['supplyManual'],
          },
        ],
      },
      'fields': [
        {
          'key': 'roomSetpoint',
          'label': 'Temperatura zadana pomieszczenia',
          'group': 'SETPOINTS',
          'tier': 'USER',
          'unit': 'C',
          'min': 5,
          'max': 30,
          'step': 0.5,
          'description': 'Temperatura, do której dąży regulator pogodowy.',
          'applied': 22.0,
          'appliedAt': at,
          'requested': null,
          'status': 'IN_SYNC',
          'rejectReason': null,
          'writable': false,
        },
      ],
      'notRemote': {
        'SERVICE': <Object?>[
          'coPumpOn',
          'coPumpHysteresis',
          'dhwHysteresis',
          'dhwMaxPriority',
          'coBreakAfterPriority',
          'dhwCoolingGuard',
          'pumpsWhenBoilerOff',
          'noDhwSensor',
        ],
        'LOCAL_ONLY': <Object?>[
          'regulation',
          'pid*',
          'combustionProfile',
          'feed*',
          'fan*',
          'sustain*',
          'minPower',
          'maxPower',
          'minSetpoint',
          'maxSetpoint',
          'minReturn',
          'returnHysteresis',
          'valve*',
          'outputs',
          'mode(ACTIVE)',
        ],
      },
      'diagnostics': {'supervisor_level': 'ok', 'armed': false},
      'weather': {
        'forecastState': 'ok',
        'forecastWeight': 0.6,
        'forecastOutdoorC': 3.5,
        'measuredOutdoorC': null,
        'predictedOutdoorC': 3.5,
        'hypotheticalSupplyTargetC': 38.0,
        'decisionReason': 'heating-curve',
        'sentToDevice': null,
      },
    };
  }
}
