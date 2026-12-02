import 'package:gi_core_api/gi_core_api.dart';
import 'package:meta/meta.dart';

/// How long a GI Boiler reading counts as current. GI Core never marks an
/// entity unavailable: a missing sensor is a key the firmware omits and Core
/// keeps the old value, so the age of `lastSeenAt` is the only signal. Two
/// minutes is the threshold of `deviceOnline` in `boiler/config`.
const Duration boilerStaleAfter = Duration(minutes: 2);

/// Where a temperature comes from, decided by the entity name prefix alone.
enum BoilerOrigin {
  /// `boiler.*`: measured by a sensor.
  measured,

  /// `sim.*`: a simulation value.
  simulated,

  /// `shadow.*`: computed by the controller, not measured.
  computed,
}

/// Why a reading has no value to show.
enum BoilerReadingState {
  /// A numeric value younger than [boilerStaleAfter].
  current,

  /// The entity exists but was last seen too long ago.
  stale,

  /// No such entity, no usable value, or the entity reports itself
  /// unavailable.
  unavailable,
}

/// One number of the device with its origin and age. [value] is `null`
/// unless [state] is [BoilerReadingState.current]: a stale or missing value
/// is never replaced by zero.
@immutable
final class BoilerReading {
  const new({required this.state, this.value, this.origin, this.lastSeenAt});

  static const missing = BoilerReading(state: BoilerReadingState.unavailable);

  final BoilerReadingState state;
  final double? value;
  final BoilerOrigin? origin;

  /// When Core last saw the entity; also kept for stale readings so the
  /// screen can say how old the last one is.
  final DateTime? lastSeenAt;

  bool get isCurrent => state == BoilerReadingState.current;

  @override
  bool operator ==(Object other) =>
      other is BoilerReading &&
      other.state == state &&
      other.value == value &&
      other.origin == origin &&
      other.lastSeenAt == lastSeenAt;

  @override
  int get hashCode => Object.hash(state, value, origin, lastSeenAt);
}

/// A computed command of the SHADOW controller (`shadow.feeder_cmd`, ...).
/// It says what the controller WOULD do; it is never the state of an output.
enum BoilerCommand { requested, notRequested, unknown }

/// Why the screen has to warn that this is not plain observation.
enum BoilerWarning {
  /// No current `device.mode` reading: the mode is not confirmed.
  modeUnknown,

  /// `device.mode` (or the configuration) names a mode other than `SHADOW`.
  modeNotShadow,

  /// `diag.armed` is true: the outputs may be driven by the device.
  armed,

  /// `device.actuator_state` is current and is not `unavailable`.
  actuatorState,
}

/// Bits of `shadow.alarm_mask` and `diag.alarm_mask` (firmware `types.h`).
enum BoilerAlarm {
  boilerSensor(0),
  overheat(1),
  feederOverheat(2),
  ignitionFailed(3),
  hardwareNotApproved(4),
  valveBlocked(5),
  noFuel(6),

  /// Suspected combustion outage: a supervised stop, latched until it is
  /// acknowledged at the device.
  combustionOutage(7),
  hardOverheat(8);

  new(this.bit);

  final int bit;

  /// The alarm of [bit], or `null` for a bit the app does not know.
  static BoilerAlarm? ofBit(int bit) {
    for (final alarm in values) {
      if (alarm.bit == bit) return alarm;
    }
    return null;
  }
}

/// The decoded `shadow.alarm_mask`.
@immutable
final class BoilerAlarms {
  const new({required this.known, required this.unknownBits, this.mask});

  /// Decodes [value]; a value that is not a whole, non-negative number is
  /// [unavailable].
  factory decode(double? value) {
    if (value == null ||
        value < 0 ||
        value != value.truncateToDouble() ||
        value > 0xFFFFFFFF) {
      return unavailable;
    }
    final mask = value.toInt();
    final unknown = <int>[
      for (var bit = 0; bit < 32; bit++)
        if (mask & (1 << bit) != 0 && BoilerAlarm.ofBit(bit) == null) bit,
    ];
    return BoilerAlarms(known: true, mask: mask, unknownBits: unknown);
  }

  /// No current mask: the alarms are not known, which is not "no alarms".
  static const unavailable = BoilerAlarms(known: false, unknownBits: <int>[]);

  /// The mask was read.
  final bool known;
  final int? mask;

  /// Set bits without a known meaning.
  final List<int> unknownBits;

  /// Known alarms of the mask, lowest bit first.
  List<BoilerAlarm> get active => [
    for (final alarm in BoilerAlarm.values)
      if (mask != null && mask! & (1 << alarm.bit) != 0) alarm,
  ];

  bool get isClear => known && active.isEmpty && unknownBits.isEmpty;
}

/// Everything the GI Boiler screen shows, derived from the entities of
/// `GET /devices/:id` and `GET /devices/:id/boiler/config` at one instant.
/// Pure: the screen only formats it.
@immutable
final class BoilerSnapshot {
  const new({
    required this.deviceName,
    required this.warnings,
    required this.mode,
    required this.boiler,
    required this.returnPipe,
    required this.valve,
    required this.dhw,
    required this.room,
    required this.outdoor,
    required this.forecastOutdoor,
    required this.roomSetpoint,
    required this.effectiveSetpoint,
    required this.weatherSupplyTarget,
    required this.powerDemand,
    required this.state,
    required this.feeder,
    required this.fan,
    required this.pumpCo,
    required this.pumpDhw,
    required this.valveCommand,
    required this.alarms,
    required this.flueTemperature,
    required this.flueIsGas,
    required this.feederTemperature,
    required this.fuelEstimateKg,
    required this.supervisorLevel,
    required this.configOnline,
    required this.revision,
    required this.newestReading,
  });

  /// Reads [detail] (and [config], when it arrived) at [now].
  factory build({
    required DeviceDetail detail,
    required DateTime now,
    BoilerConfig? config,
  }) {
    final entities = {
      for (final entity in detail.entities)
        if (entity.enabled) entity.sourceName: entity,
    };

    BoilerReading numeric(String key) {
      final entity = entities[key];
      return entity == null ? BoilerReading.missing : _readNumber(entity, now);
    }

    String? text(String key) {
      final entity = entities[key];
      if (entity == null || !_isFresh(entity, now)) return null;
      return switch (entity.value) {
        EntityValueText(:final value) => value.trim(),
        _ => null,
      };
    }

    BoilerCommand command(String key) {
      final entity = entities[key];
      if (entity == null || !_isFresh(entity, now)) {
        return BoilerCommand.unknown;
      }
      return switch (entity.value) {
        EntityValueBoolean(:final value) =>
          value ? BoilerCommand.requested : BoilerCommand.notRequested,
        EntityValueNumber(:final value) =>
          value != 0 ? BoilerCommand.requested : BoilerCommand.notRequested,
        _ => BoilerCommand.unknown,
      };
    }

    BoilerReading temperature(String name) {
      // A change of source creates a new entity and leaves the old one, so
      // a current reading beats a stale or unavailable one, then the newest
      // wins; on a tie measured beats simulated beats computed.
      BoilerReading? best;
      for (final (prefix, origin) in _prefixes) {
        final entity = entities['$prefix$name'];
        if (entity == null) continue;
        final candidate = _readNumber(entity, now, origin: origin);
        if (best == null || _better(candidate, best)) best = candidate;
      }
      return best ?? BoilerReading.missing;
    }

    final mode = text('device.mode')?.toUpperCase();
    final actuator = text('device.actuator_state')?.toLowerCase();
    // Read from all entities: disabling the entity must not hide the warning.
    final armedByEntity = detail.entities
        .where((entity) => entity.sourceName == 'diag.armed')
        .any((entity) => _truthy(entity.value.raw));
    final armed =
        _truthy(config?.diagnostics['armed']) ||
        // A stale or unavailable `true` is no proof that the outputs are
        // safe, so it still warns.
        armedByEntity;
    final configMode = config?.mode;
    final warnings = <BoilerWarning>[
      if (mode == null) BoilerWarning.modeUnknown,
      if ((mode != null && mode != 'SHADOW') ||
          (configMode != null && configMode.toUpperCase() != 'SHADOW'))
        BoilerWarning.modeNotShadow,
      if (armed) BoilerWarning.armed,
      if (actuator != null && actuator != 'unavailable')
        BoilerWarning.actuatorState,
    ];

    final flueSurface = numeric('diag.flue_surface_c');
    final flueGas = numeric('diag.flue_gas_c');
    final flueIsGas = flueGas.isCurrent && !_newer(flueSurface, flueGas);

    final seen = [for (final entity in entities.values) ?entity.lastSeenAt]
      ..sort();

    final field = config?.field('roomSetpoint');
    final appliedAt = field?.appliedAt;
    final setpoint = field?.applied;
    final setpointCurrent =
        setpoint != null &&
        appliedAt != null &&
        now.difference(appliedAt) <= boilerStaleAfter;

    return BoilerSnapshot(
      deviceName: detail.name,
      warnings: List.unmodifiable(warnings),
      mode: mode,
      boiler: temperature('temp_boiler'),
      returnPipe: temperature('temp_return'),
      valve: temperature('temp_valve'),
      dhw: temperature('temp_dhw'),
      room: temperature('temp_room'),
      outdoor: temperature('temp_outdoor'),
      forecastOutdoor: numeric('weather.forecast_outdoor'),
      roomSetpoint: setpointCurrent ? setpoint : null,
      effectiveSetpoint: numeric('shadow.setpoint_effective'),
      weatherSupplyTarget: numeric('shadow.weather_supply_target'),
      powerDemand: numeric('shadow.power_demand'),
      state: text('shadow.state'),
      feeder: command('shadow.feeder_cmd'),
      fan: command('shadow.fan_cmd'),
      pumpCo: command('shadow.pump_co_cmd'),
      pumpDhw: command('shadow.pump_dhw_cmd'),
      valveCommand: text('shadow.valve_cmd')?.toLowerCase(),
      // The device health block carries the same mask.
      alarms: BoilerAlarms.decode(
        numeric('shadow.alarm_mask').value ?? numeric('diag.alarm_mask').value,
      ),
      flueTemperature: flueIsGas ? flueGas : flueSurface,
      flueIsGas: flueIsGas,
      feederTemperature: numeric('diag.feeder_temp_c'),
      fuelEstimateKg: numeric('diag.fuel_estimate_kg'),
      supervisorLevel: text('diag.supervisor_level'),
      configOnline: config?.deviceOnline,
      revision: config?.revision,
      newestReading: seen.isEmpty ? null : seen.last,
    );
  }

  static const List<(String, BoilerOrigin)> _prefixes = [
    ('boiler.', BoilerOrigin.measured),
    ('sim.', BoilerOrigin.simulated),
    ('shadow.', BoilerOrigin.computed),
  ];

  final String deviceName;
  final List<BoilerWarning> warnings;

  /// Upper-case `device.mode` while it is current, else `null`.
  final String? mode;

  final BoilerReading boiler;
  final BoilerReading returnPipe;
  final BoilerReading valve;
  final BoilerReading dhw;
  final BoilerReading room;
  final BoilerReading outdoor;
  final BoilerReading forecastOutdoor;

  /// `roomSetpoint` confirmed by the device, or `null`.
  final double? roomSetpoint;

  final BoilerReading effectiveSetpoint;
  final BoilerReading weatherSupplyTarget;
  final BoilerReading powerDemand;

  /// `shadow.state` (`OFF`, `IGNITION`, ...) while current.
  final String? state;

  final BoilerCommand feeder;
  final BoilerCommand fan;
  final BoilerCommand pumpCo;
  final BoilerCommand pumpDhw;

  /// `open`, `close` or `hold` while current.
  final String? valveCommand;

  final BoilerAlarms alarms;
  final BoilerReading flueTemperature;

  /// Whether [flueTemperature] is a gas temperature (thermocouple) and not a
  /// surface one.
  final bool flueIsGas;

  final BoilerReading feederTemperature;

  /// An estimate, never a measurement.
  final BoilerReading fuelEstimateKg;

  final String? supervisorLevel;

  /// `deviceOnline` of the configuration; `null` before it arrived.
  final bool? configOnline;
  final int? revision;

  /// When Core last saw any entity of the device.
  final DateTime? newestReading;

  bool get hasWarning => warnings.isNotEmpty;

  /// The controller reports armed outputs, whatever `device.mode` says: its
  /// computed commands must not be presented as hypothetical.
  bool get isArmed => warnings.contains(BoilerWarning.armed);

  /// Whether no temperature reading of the device is current.
  bool get hasNoCurrentTemperature => ![
    boiler,
    returnPipe,
    valve,
    dhw,
    room,
    outdoor,
  ].any((reading) => reading.isCurrent);

  static bool _isFresh(DeviceEntity entity, DateTime now) {
    final seen = entity.lastSeenAt;
    return entity.availability &&
        seen != null &&
        now.difference(seen) <= boilerStaleAfter;
  }

  static BoilerReading _readNumber(
    DeviceEntity entity,
    DateTime now, {
    BoilerOrigin? origin,
  }) {
    final seen = entity.lastSeenAt;
    final number = switch (entity.value) {
      EntityValueNumber(:final value) when value.isFinite => value.toDouble(),
      _ => null,
    };
    final state = !entity.availability || number == null || seen == null
        ? BoilerReadingState.unavailable
        : now.difference(seen) > boilerStaleAfter
        ? BoilerReadingState.stale
        : BoilerReadingState.current;
    return BoilerReading(
      state: state,
      value: state == BoilerReadingState.current ? number : null,
      origin: origin,
      lastSeenAt: seen,
    );
  }

  static int _rank(BoilerReading reading) => switch (reading.state) {
    BoilerReadingState.current => 2,
    BoilerReadingState.stale => 1,
    BoilerReadingState.unavailable => 0,
  };

  /// Whether [a] should replace [b]: a better state, or the same state and
  /// seen later.
  static bool _better(BoilerReading a, BoilerReading b) {
    final byState = _rank(a) - _rank(b);
    return byState != 0 ? byState > 0 : _newer(a, b);
  }

  /// Whether [a] was seen after [b]; an unseen reading is never newer, and
  /// any seen one is newer than an unseen one.
  static bool _newer(BoilerReading a, BoilerReading b) {
    final seenA = a.lastSeenAt;
    final seenB = b.lastSeenAt;
    if (seenA == null) return false;
    if (seenB == null) return true;
    return seenA.isAfter(seenB);
  }

  static bool _truthy(Object? value) => switch (value) {
    final bool v => v,
    final num v => v != 0,
    final String v => const {
      'true',
      '1',
      'yes',
      'on',
    }.contains(v.trim().toLowerCase()),
    _ => false,
  };
}
