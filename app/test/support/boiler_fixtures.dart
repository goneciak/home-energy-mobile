import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/boiler/data/boiler_read_source.dart';

/// Id of the GI Boiler of the tests.
const boilerDeviceId = '9d3c6a52-1f0e-4c8b-a6d2-0b7e5f4a1c0b';

/// "Now" of the boiler tests (UTC).
final boilerNow = DateTime.utc(2026, 11, 18, 7, 41);

/// One entity of a GI Boiler: `sourceName` is the firmware key. [seenAgo]
/// is its age at [now]; `null` leaves `lastSeenAt` empty.
DeviceEntity boilerEntity(
  String sourceName,
  Object? value, {
  DateTime? now,
  Duration? seenAgo = const Duration(seconds: 12),
  String? unit,
  bool availability = true,
  bool enabled = true,
}) => DeviceEntity(
  id: 'ent-$sourceName',
  displayName: sourceName,
  sourceName: sourceName,
  readable: true,
  writable: false,
  availability: availability,
  enabled: enabled,
  domain: value is bool ? EntityDomain.binarySensor : EntityDomain.sensor,
  unit: unit,
  value: EntityValue.parse(value),
  lastSeenAt: seenAgo == null ? null : (now ?? boilerNow).subtract(seenAgo),
);

/// The entities a healthy GI Boiler in SHADOW mode publishes (names of
/// `shadow_telemetry.cpp` and `diag_readings.cpp`), all seen [seenAgo] ago.
/// [overrides] replaces entities by `sourceName`; a `null` entry removes
/// one.
List<DeviceEntity> shadowBoilerEntities({
  DateTime? now,
  Duration seenAgo = const Duration(seconds: 12),
  Map<String, DeviceEntity?> overrides = const {},
}) {
  DeviceEntity e(String key, Object? value, [String? unit]) =>
      boilerEntity(key, value, now: now, seenAgo: seenAgo, unit: unit);
  final entities = [
    e('boiler.temp_boiler', 62.5, '°C'),
    e('boiler.temp_return', 48.0, '°C'),
    e('boiler.temp_valve', 45.5, '°C'),
    e('boiler.temp_dhw', 51.0, '°C'),
    e('boiler.temp_room', 21.5, '°C'),
    e('boiler.temp_outdoor', 4.5, '°C'),
    e('device.mode', 'SHADOW'),
    e('device.actuator_state', 'unavailable'),
    e('shadow.setpoint_effective', 65.0, '°C'),
    e('shadow.state', 'WORKING'),
    e('shadow.power_demand', 40.0, '%'),
    e('shadow.feeder_cmd', true),
    e('shadow.fan_cmd', true),
    e('shadow.pump_co_cmd', true),
    e('shadow.pump_dhw_cmd', false),
    e('shadow.valve_cmd', 'hold'),
    e('shadow.alarm_mask', 0),
    e('shadow.weather_supply_target', 38.0, '°C'),
    e('weather.forecast_outdoor', 3.5, '°C'),
    e('diag.supervisor_level', 'ok'),
    e('diag.feeder_temp_c', 35.0, 'C'),
    e('diag.flue_surface_c', 120.0, 'C'),
    e('diag.fuel_estimate_kg', 180.0, 'kg'),
  ];
  final bySource = {for (final entity in entities) entity.sourceName: entity};
  for (final MapEntry(:key, :value) in overrides.entries) {
    if (value == null) {
      bySource.remove(key);
    } else {
      bySource[key] = value;
    }
  }
  return bySource.values.toList();
}

/// Details of a GI Boiler device.
DeviceDetail boilerDetail({
  List<DeviceEntity>? entities,
  String id = boilerDeviceId,
  String name = 'GI Boiler',
  String? homeId,
}) => DeviceDetail(
  id: id,
  name: name,
  enabled: true,
  heatingSuspended: false,
  fallbackThresholdMs: 120000,
  boilerEstimateWindowMinutes: 10,
  dryRun: false,
  configurationVersion: 1,
  homeId: homeId,
  communicationMode: CommunicationMode.giEdgeV1,
  connectivityState: ConnectivityState.online,
  entities: entities ?? shadowBoilerEntities(),
);

/// `GET /devices/:id/boiler/config` of a device that publishes its
/// configuration; [roomSetpoint] is the device-confirmed value.
BoilerConfig boilerConfig({
  DateTime? now,
  double? roomSetpoint = 22.0,
  Duration appliedAgo = const Duration(seconds: 20),
  bool online = true,
  String mode = 'SHADOW',
  Map<String, Object?> diagnostics = const {'supervisor_level': 'ok'},
}) => BoilerConfig(
  deviceId: boilerDeviceId,
  supported: true,
  mode: mode,
  revision: 12,
  syncedAt: (now ?? boilerNow).subtract(appliedAgo),
  deviceOnline: online,
  fields: [
    BoilerConfigField(
      key: 'roomSetpoint',
      unit: 'C',
      applied: roomSetpoint,
      appliedAt: roomSetpoint == null
          ? null
          : (now ?? boilerNow).subtract(appliedAgo),
    ),
  ],
  diagnostics: diagnostics,
  weather: const BoilerWeather(forecastOutdoorC: 3.5),
);

/// Scriptable [BoilerReadSource]: answers with [result] or throws [failure];
/// every call is recorded.
class FakeBoilerSource implements BoilerReadSource {
  new({this.result});

  BoilerConfig? result;
  ApiFailure? failure;
  final List<String> calls = [];

  @override
  Future<BoilerConfig> config(String deviceId) async {
    calls.add(deviceId);
    if (failure case final failure?) throw failure;
    return result ?? (throw const ApiFailure.routeAbsent());
  }
}
