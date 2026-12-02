// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'boiler_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BoilerConfig _$BoilerConfigFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_BoilerConfig', json, ($checkedConvert) {
  final val = _BoilerConfig(
    deviceId: $checkedConvert('deviceId', (v) => v as String),
    homeId: $checkedConvert('homeId', (v) => v as String?),
    supported: $checkedConvert('supported', (v) => v as bool? ?? false),
    mode: $checkedConvert('mode', (v) => v as String?),
    notice: $checkedConvert('notice', (v) => v as String?),
    revision: $checkedConvert('revision', (v) => (v as num?)?.toInt()),
    syncedAt: $checkedConvert(
      'syncedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    deviceOnline: $checkedConvert('deviceOnline', (v) => v as bool? ?? false),
    strategy: $checkedConvert(
      'strategy',
      (v) =>
          v == null ? null : BoilerStrategy.fromJson(v as Map<String, dynamic>),
    ),
    fields: $checkedConvert(
      'fields',
      (v) =>
          (v as List<dynamic>?)
              ?.map(
                (e) => BoilerConfigField.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <BoilerConfigField>[],
    ),
    notRemote: $checkedConvert(
      'notRemote',
      (v) => v == null ? const BoilerNotRemote() : BoilerNotRemote.parse(v),
    ),
    diagnostics: $checkedConvert(
      'diagnostics',
      (v) => v as Map<String, dynamic>? ?? const <String, Object?>{},
    ),
    weather: $checkedConvert(
      'weather',
      (v) =>
          v == null ? null : BoilerWeather.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$BoilerConfigToJson(_BoilerConfig instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'homeId': instance.homeId,
      'supported': instance.supported,
      'mode': instance.mode,
      'notice': instance.notice,
      'revision': instance.revision,
      'syncedAt': instance.syncedAt?.toIso8601String(),
      'deviceOnline': instance.deviceOnline,
      'strategy': instance.strategy?.toJson(),
      'fields': instance.fields.map((e) => e.toJson()).toList(),
      'notRemote': BoilerNotRemote.encode(instance.notRemote),
      'diagnostics': instance.diagnostics,
      'weather': instance.weather?.toJson(),
    };

_BoilerConfigField _$BoilerConfigFieldFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_BoilerConfigField', json, ($checkedConvert) {
      final val = _BoilerConfigField(
        key: $checkedConvert('key', (v) => v as String),
        label: $checkedConvert('label', (v) => v as String?),
        group: $checkedConvert('group', (v) => v as String?),
        tier: $checkedConvert('tier', (v) => v as String?),
        unit: $checkedConvert('unit', (v) => v as String?),
        description: $checkedConvert('description', (v) => v as String?),
        min: $checkedConvert('min', (v) => (v as num?)?.toDouble()),
        max: $checkedConvert('max', (v) => (v as num?)?.toDouble()),
        step: $checkedConvert('step', (v) => (v as num?)?.toDouble()),
        options: $checkedConvert('options', (v) => v as List<dynamic>?),
        applied: $checkedConvert('applied', (v) => (v as num?)?.toDouble()),
        appliedAt: $checkedConvert(
          'appliedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        requested: $checkedConvert('requested', (v) => (v as num?)?.toDouble()),
        status: $checkedConvert('status', (v) => v as String?),
        rejectReason: $checkedConvert('rejectReason', (v) => v as String?),
        writable: $checkedConvert('writable', (v) => v as bool? ?? false),
      );
      return val;
    });

Map<String, dynamic> _$BoilerConfigFieldToJson(_BoilerConfigField instance) =>
    <String, dynamic>{
      'key': instance.key,
      'label': instance.label,
      'group': instance.group,
      'tier': instance.tier,
      'unit': instance.unit,
      'description': instance.description,
      'min': instance.min,
      'max': instance.max,
      'step': instance.step,
      'options': instance.options,
      'applied': instance.applied,
      'appliedAt': instance.appliedAt?.toIso8601String(),
      'requested': instance.requested,
      'status': instance.status,
      'rejectReason': instance.rejectReason,
      'writable': instance.writable,
    };

_BoilerWeather _$BoilerWeatherFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_BoilerWeather', json, ($checkedConvert) {
      final val = _BoilerWeather(
        forecastState: $checkedConvert('forecastState', (v) => v as String?),
        forecastWeight: $checkedConvert(
          'forecastWeight',
          (v) => (v as num?)?.toDouble(),
        ),
        forecastBiasC: $checkedConvert(
          'forecastBiasC',
          (v) => (v as num?)?.toDouble(),
        ),
        forecastAppliedBiasC: $checkedConvert(
          'forecastAppliedBiasC',
          (v) => (v as num?)?.toDouble(),
        ),
        forecastSpreadC: $checkedConvert(
          'forecastSpreadC',
          (v) => (v as num?)?.toDouble(),
        ),
        forecastSamples: $checkedConvert(
          'forecastSamples',
          (v) => (v as num?)?.toDouble(),
        ),
        forecastOutdoorC: $checkedConvert(
          'forecastOutdoorC',
          (v) => (v as num?)?.toDouble(),
        ),
        measuredOutdoorC: $checkedConvert(
          'measuredOutdoorC',
          (v) => (v as num?)?.toDouble(),
        ),
        predictedOutdoorC: $checkedConvert(
          'predictedOutdoorC',
          (v) => (v as num?)?.toDouble(),
        ),
        hypotheticalSupplyTargetC: $checkedConvert(
          'hypotheticalSupplyTargetC',
          (v) => (v as num?)?.toDouble(),
        ),
        rawSupplyTargetC: $checkedConvert(
          'rawSupplyTargetC',
          (v) => (v as num?)?.toDouble(),
        ),
        decisionReason: $checkedConvert('decisionReason', (v) => v as String?),
        sentToDevice: $checkedConvert('sentToDevice', (v) => v),
      );
      return val;
    });

Map<String, dynamic> _$BoilerWeatherToJson(_BoilerWeather instance) =>
    <String, dynamic>{
      'forecastState': instance.forecastState,
      'forecastWeight': instance.forecastWeight,
      'forecastBiasC': instance.forecastBiasC,
      'forecastAppliedBiasC': instance.forecastAppliedBiasC,
      'forecastSpreadC': instance.forecastSpreadC,
      'forecastSamples': instance.forecastSamples,
      'forecastOutdoorC': instance.forecastOutdoorC,
      'measuredOutdoorC': instance.measuredOutdoorC,
      'predictedOutdoorC': instance.predictedOutdoorC,
      'hypotheticalSupplyTargetC': instance.hypotheticalSupplyTargetC,
      'rawSupplyTargetC': instance.rawSupplyTargetC,
      'decisionReason': instance.decisionReason,
      'sentToDevice': instance.sentToDevice,
    };

_BoilerStrategy _$BoilerStrategyFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_BoilerStrategy', json, ($checkedConvert) {
      final val = _BoilerStrategy(
        active: $checkedConvert('active', (v) => v as String?),
        requested: $checkedConvert('requested', (v) => v as String?),
        available: $checkedConvert(
          'available',
          (v) => v as List<dynamic>? ?? const <Object?>[],
        ),
      );
      return val;
    });

Map<String, dynamic> _$BoilerStrategyToJson(_BoilerStrategy instance) =>
    <String, dynamic>{
      'active': instance.active,
      'requested': instance.requested,
      'available': instance.available,
    };
