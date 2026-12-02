import 'package:freezed_annotation/freezed_annotation.dart';

part 'boiler_config.freezed.dart';
part 'boiler_config.g.dart';

/// `GET /devices/:id/boiler/config` (`BoilerConfigController_get`): what a GI
/// Boiler in SHADOW mode reports back about its configuration, with forecast
/// diagnostics. Read only; the app never sends a configuration change.
///
/// Only the fields the app shows are decoded. [mode] is written into the
/// response by Core as a constant, so the `device.mode` entity is the
/// authority on the operating mode. [diagnostics] and [weather] carry no
/// timestamps and may be stale.
@freezed
abstract class BoilerConfig with _$BoilerConfig {
  const factory({
    required String deviceId,
    String? homeId,

    /// Whether the device publishes `config.revision` at all.
    @Default(false) bool supported,
    String? mode,
    String? notice,
    int? revision,
    DateTime? syncedAt,

    /// Latest `config.*` reading younger than 2 minutes.
    @Default(false) bool deviceOnline,
    BoilerStrategy? strategy,
    @Default(<BoilerConfigField>[]) List<BoilerConfigField> fields,

    /// Settings that cannot be changed through the API.
    @JsonKey(fromJson: BoilerNotRemote.parse, toJson: BoilerNotRemote.encode)
    @Default(BoilerNotRemote())
    BoilerNotRemote notRemote,

    /// `diag.*` readings without the prefix (`supervisor_level`, `armed`).
    @Default(<String, Object?>{}) Map<String, Object?> diagnostics,
    BoilerWeather? weather,
  }) = _BoilerConfig;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$BoilerConfigFromJson(json);

  /// The field with [key], or `null`.
  BoilerConfigField? field(String key) {
    for (final field in fields) {
      if (field.key == key) return field;
    }
    return null;
  }
}

/// The `notRemote` block of [BoilerConfig] (`NOT_REMOTE` of Core's
/// catalogue): names, some with a `*` wildcard, of settings the API never
/// accepts. The app only reads it, so an unexpected shape is empty rather
/// than a decoding failure of the whole configuration.
@immutable
final class BoilerNotRemote {
  const new({this.service = const [], this.localOnly = const []});

  factory parse(Object? json) {
    if (json is! Map) return const BoilerNotRemote();
    List<String> names(String key) => switch (json[key]) {
      final List<Object?> list => List.unmodifiable(list.whereType<String>()),
      _ => const [],
    };
    return BoilerNotRemote(
      service: names('SERVICE'),
      localOnly: names('LOCAL_ONLY'),
    );
  }

  /// `SERVICE`: service settings.
  final List<String> service;

  /// `LOCAL_ONLY`: settings changed only on the device.
  final List<String> localOnly;

  static Map<String, Object?> encode(BoilerNotRemote value) => {
    'SERVICE': value.service,
    'LOCAL_ONLY': value.localOnly,
  };

  @override
  bool operator ==(Object other) =>
      other is BoilerNotRemote &&
      _same(other.service, service) &&
      _same(other.localOnly, localOnly);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(service), Object.hashAll(localOnly));

  static bool _same(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// One setting of the catalogue as the device confirmed it. Only the
/// device-confirmed value [applied] is read; whether the caller may write it
/// is ignored (the screen is read only).
@freezed
abstract class BoilerConfigField with _$BoilerConfigField {
  const factory({
    required String key,
    String? label,
    String? group,

    /// `USER`, `ADVANCED` or `READONLY`.
    String? tier,
    String? unit,
    String? description,
    double? min,
    double? max,
    double? step,
    List<Object?>? options,
    double? applied,
    DateTime? appliedAt,

    /// Write bookkeeping of the settings screen of the web panel; unused.
    double? requested,
    String? status,
    String? rejectReason,
    @Default(false) bool writable,
  }) = _BoilerConfigField;

  factory fromJson(Map<String, dynamic> json) =>
      _$BoilerConfigFieldFromJson(json);
}

/// The forecast block of [BoilerConfig]: values the controller computed, not
/// outputs. All of them may be `null` or old.
@freezed
abstract class BoilerWeather with _$BoilerWeather {
  const factory({
    String? forecastState,
    double? forecastWeight,
    double? forecastBiasC,
    double? forecastAppliedBiasC,
    double? forecastSpreadC,
    double? forecastSamples,
    double? forecastOutdoorC,

    /// Read by Core from an entity current firmware does not publish; the
    /// outdoor temperature comes from the `boiler.temp_outdoor` entity.
    double? measuredOutdoorC,
    double? predictedOutdoorC,
    double? hypotheticalSupplyTargetC,
    double? rawSupplyTargetC,
    String? decisionReason,
    Object? sentToDevice,
  }) = _BoilerWeather;

  factory fromJson(Map<String, dynamic> json) => _$BoilerWeatherFromJson(json);
}

/// Strategy selection of the web panel (unused by the app).
@freezed
abstract class BoilerStrategy with _$BoilerStrategy {
  const factory({
    String? active,
    String? requested,
    @Default(<Object?>[]) List<Object?> available,
  }) = _BoilerStrategy;

  factory fromJson(Map<String, dynamic> json) => _$BoilerStrategyFromJson(json);
}
