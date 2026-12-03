// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'environment_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Environment endpoints of the saved appliance; only read once signed in,
/// i.e. when a client exists.

@ProviderFor(environmentSource)
final environmentSourceProvider = EnvironmentSourceProvider._();

/// Environment endpoints of the saved appliance; only read once signed in,
/// i.e. when a client exists.

final class EnvironmentSourceProvider
    extends
        $FunctionalProvider<
          EnvironmentSource,
          EnvironmentSource,
          EnvironmentSource
        >
    with $Provider<EnvironmentSource> {
  /// Environment endpoints of the saved appliance; only read once signed in,
  /// i.e. when a client exists.
  EnvironmentSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'environmentSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$environmentSourceHash();

  @$internal
  @override
  $ProviderElement<EnvironmentSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  EnvironmentSource create(Ref ref) {
    return environmentSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EnvironmentSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EnvironmentSource>(value),
    );
  }
}

String _$environmentSourceHash() => r'dc8a1e2e2c2a4f36eb6e4c757792bbcc6a7a4710';

/// The zone weather hours and sun times are shown in: the home zone from
/// `/settings/system` when the role may read it, otherwise the phone's.

@ProviderFor(houseZone)
final houseZoneProvider = HouseZoneProvider._();

/// The zone weather hours and sun times are shown in: the home zone from
/// `/settings/system` when the role may read it, otherwise the phone's.

final class HouseZoneProvider
    extends $FunctionalProvider<ScheduleZone, ScheduleZone, ScheduleZone>
    with $Provider<ScheduleZone> {
  /// The zone weather hours and sun times are shown in: the home zone from
  /// `/settings/system` when the role may read it, otherwise the phone's.
  HouseZoneProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'houseZoneProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$houseZoneHash();

  @$internal
  @override
  $ProviderElement<ScheduleZone> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScheduleZone create(Ref ref) {
    return houseZone(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScheduleZone value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScheduleZone>(value),
    );
  }
}

String _$houseZoneHash() => r'531fdf83b897fc7fee6c802a2080500e99145156';

/// `GET /weather/current` for the data of [scope] (`DataScope.key`): read for
/// the Home tile, again each time the weather screen opens and on refresh.
///
/// Keyed by [scope] because Home keeps it alive across a change of home, and
/// a provider rebuilt in place would go on showing the previous home's value
/// while the new read runs or after it failed.

@ProviderFor(weatherCurrent)
final weatherCurrentProvider = WeatherCurrentFamily._();

/// `GET /weather/current` for the data of [scope] (`DataScope.key`): read for
/// the Home tile, again each time the weather screen opens and on refresh.
///
/// Keyed by [scope] because Home keeps it alive across a change of home, and
/// a provider rebuilt in place would go on showing the previous home's value
/// while the new read runs or after it failed.

final class WeatherCurrentProvider
    extends
        $FunctionalProvider<
          AsyncValue<EnvironmentResult<WeatherEnvelope<CurrentWeather>>>,
          EnvironmentResult<WeatherEnvelope<CurrentWeather>>,
          FutureOr<EnvironmentResult<WeatherEnvelope<CurrentWeather>>>
        >
    with
        $FutureModifier<EnvironmentResult<WeatherEnvelope<CurrentWeather>>>,
        $FutureProvider<EnvironmentResult<WeatherEnvelope<CurrentWeather>>> {
  /// `GET /weather/current` for the data of [scope] (`DataScope.key`): read for
  /// the Home tile, again each time the weather screen opens and on refresh.
  ///
  /// Keyed by [scope] because Home keeps it alive across a change of home, and
  /// a provider rebuilt in place would go on showing the previous home's value
  /// while the new read runs or after it failed.
  WeatherCurrentProvider._({
    required WeatherCurrentFamily super.from,
    required ScopeKey? super.argument,
  }) : super(
         retry: null,
         name: r'weatherCurrentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$weatherCurrentHash();

  @override
  String toString() {
    return r'weatherCurrentProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<EnvironmentResult<WeatherEnvelope<CurrentWeather>>>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<EnvironmentResult<WeatherEnvelope<CurrentWeather>>> create(Ref ref) {
    final argument = this.argument as ScopeKey?;
    return weatherCurrent(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WeatherCurrentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$weatherCurrentHash() => r'68b0458c729e9801cc9893da391e6cddb2f31599';

/// `GET /weather/current` for the data of [scope] (`DataScope.key`): read for
/// the Home tile, again each time the weather screen opens and on refresh.
///
/// Keyed by [scope] because Home keeps it alive across a change of home, and
/// a provider rebuilt in place would go on showing the previous home's value
/// while the new read runs or after it failed.

final class WeatherCurrentFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<EnvironmentResult<WeatherEnvelope<CurrentWeather>>>,
          ScopeKey?
        > {
  WeatherCurrentFamily._()
    : super(
        retry: null,
        name: r'weatherCurrentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `GET /weather/current` for the data of [scope] (`DataScope.key`): read for
  /// the Home tile, again each time the weather screen opens and on refresh.
  ///
  /// Keyed by [scope] because Home keeps it alive across a change of home, and
  /// a provider rebuilt in place would go on showing the previous home's value
  /// while the new read runs or after it failed.

  WeatherCurrentProvider call(ScopeKey? scope) =>
      WeatherCurrentProvider._(argument: scope, from: this);

  @override
  String toString() => r'weatherCurrentProvider';
}

/// `GET /weather/hourly` (at most 72 hours, UTC).

@ProviderFor(weatherHourly)
final weatherHourlyProvider = WeatherHourlyProvider._();

/// `GET /weather/hourly` (at most 72 hours, UTC).

final class WeatherHourlyProvider
    extends
        $FunctionalProvider<
          AsyncValue<EnvironmentResult<WeatherEnvelope<List<HourlyWeather>>>>,
          EnvironmentResult<WeatherEnvelope<List<HourlyWeather>>>,
          FutureOr<EnvironmentResult<WeatherEnvelope<List<HourlyWeather>>>>
        >
    with
        $FutureModifier<
          EnvironmentResult<WeatherEnvelope<List<HourlyWeather>>>
        >,
        $FutureProvider<
          EnvironmentResult<WeatherEnvelope<List<HourlyWeather>>>
        > {
  /// `GET /weather/hourly` (at most 72 hours, UTC).
  WeatherHourlyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherHourlyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherHourlyHash();

  @$internal
  @override
  $FutureProviderElement<
    EnvironmentResult<WeatherEnvelope<List<HourlyWeather>>>
  >
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<EnvironmentResult<WeatherEnvelope<List<HourlyWeather>>>> create(
    Ref ref,
  ) {
    return weatherHourly(ref);
  }
}

String _$weatherHourlyHash() => r'aa4554db60f48ce62a2878b9bfde4a060c5a4ca3';

/// `GET /weather/daily` (UTC days).

@ProviderFor(weatherDaily)
final weatherDailyProvider = WeatherDailyProvider._();

/// `GET /weather/daily` (UTC days).

final class WeatherDailyProvider
    extends
        $FunctionalProvider<
          AsyncValue<EnvironmentResult<WeatherEnvelope<List<DailyWeather>>>>,
          EnvironmentResult<WeatherEnvelope<List<DailyWeather>>>,
          FutureOr<EnvironmentResult<WeatherEnvelope<List<DailyWeather>>>>
        >
    with
        $FutureModifier<EnvironmentResult<WeatherEnvelope<List<DailyWeather>>>>,
        $FutureProvider<
          EnvironmentResult<WeatherEnvelope<List<DailyWeather>>>
        > {
  /// `GET /weather/daily` (UTC days).
  WeatherDailyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'weatherDailyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$weatherDailyHash();

  @$internal
  @override
  $FutureProviderElement<EnvironmentResult<WeatherEnvelope<List<DailyWeather>>>>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<EnvironmentResult<WeatherEnvelope<List<DailyWeather>>>> create(
    Ref ref,
  ) {
    return weatherDaily(ref);
  }
}

String _$weatherDailyHash() => r'13b3f471c0c65c250f2306ecacb0dfa080ef7890';

/// `GET /solar/current`.

@ProviderFor(solarStatus)
final solarStatusProvider = SolarStatusProvider._();

/// `GET /solar/current`.

final class SolarStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<EnvironmentResult<SolarStatus>>,
          EnvironmentResult<SolarStatus>,
          FutureOr<EnvironmentResult<SolarStatus>>
        >
    with
        $FutureModifier<EnvironmentResult<SolarStatus>>,
        $FutureProvider<EnvironmentResult<SolarStatus>> {
  /// `GET /solar/current`.
  SolarStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'solarStatusProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$solarStatusHash();

  @$internal
  @override
  $FutureProviderElement<EnvironmentResult<SolarStatus>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<EnvironmentResult<SolarStatus>> create(Ref ref) {
    return solarStatus(ref);
  }
}

String _$solarStatusHash() => r'5b52f1dfd59c4687233294b9ad4867699ad81ba2';

/// `GET /pv/forecast`.

@ProviderFor(pvForecast)
final pvForecastProvider = PvForecastProvider._();

/// `GET /pv/forecast`.

final class PvForecastProvider
    extends
        $FunctionalProvider<
          AsyncValue<EnvironmentResult<PvForecast>>,
          EnvironmentResult<PvForecast>,
          FutureOr<EnvironmentResult<PvForecast>>
        >
    with
        $FutureModifier<EnvironmentResult<PvForecast>>,
        $FutureProvider<EnvironmentResult<PvForecast>> {
  /// `GET /pv/forecast`.
  PvForecastProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pvForecastProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pvForecastHash();

  @$internal
  @override
  $FutureProviderElement<EnvironmentResult<PvForecast>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<EnvironmentResult<PvForecast>> create(Ref ref) {
    return pvForecast(ref);
  }
}

String _$pvForecastHash() => r'a80e20d0c17b575682dad106531a0a03f4f61496';

/// `GET /devices/:id/pv-heating-plan` of device [deviceId].

@ProviderFor(pvHeatingPlan)
final pvHeatingPlanProvider = PvHeatingPlanFamily._();

/// `GET /devices/:id/pv-heating-plan` of device [deviceId].

final class PvHeatingPlanProvider
    extends
        $FunctionalProvider<
          AsyncValue<PvHeatingPlan>,
          PvHeatingPlan,
          FutureOr<PvHeatingPlan>
        >
    with $FutureModifier<PvHeatingPlan>, $FutureProvider<PvHeatingPlan> {
  /// `GET /devices/:id/pv-heating-plan` of device [deviceId].
  PvHeatingPlanProvider._({
    required PvHeatingPlanFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'pvHeatingPlanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pvHeatingPlanHash();

  @override
  String toString() {
    return r'pvHeatingPlanProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PvHeatingPlan> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PvHeatingPlan> create(Ref ref) {
    final argument = this.argument as String;
    return pvHeatingPlan(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PvHeatingPlanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pvHeatingPlanHash() => r'13dfe22ecfe0a1b411e454c95399e0d8ccd7dac8';

/// `GET /devices/:id/pv-heating-plan` of device [deviceId].

final class PvHeatingPlanFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PvHeatingPlan>, String> {
  PvHeatingPlanFamily._()
    : super(
        retry: null,
        name: r'pvHeatingPlanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `GET /devices/:id/pv-heating-plan` of device [deviceId].

  PvHeatingPlanProvider call(String deviceId) =>
      PvHeatingPlanProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'pvHeatingPlanProvider';
}
