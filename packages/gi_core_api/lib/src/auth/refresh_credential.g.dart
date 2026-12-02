// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refresh_credential.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RefreshCredential _$RefreshCredentialFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_RefreshCredential', json, ($checkedConvert) {
  final val = _RefreshCredential(
    value: $checkedConvert('value', (v) => v as String),
    obtainedAt: $checkedConvert(
      'obtainedAt',
      (v) => DateTime.parse(v as String),
    ),
    transport: $checkedConvert(
      'transport',
      (v) =>
          $enumDecodeNullable(
            _$RefreshTransportEnumMap,
            v,
            unknownValue: RefreshTransport.cookie,
          ) ??
          RefreshTransport.cookie,
    ),
    name: $checkedConvert('name', (v) => v as String? ?? 'gi_refresh_token'),
    path: $checkedConvert(
      'path',
      (v) => v as String? ?? '/api/v1/auth/refresh',
    ),
    absoluteExpiry: $checkedConvert(
      'absoluteExpiry',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    generation: $checkedConvert('generation', (v) => (v as num?)?.toInt() ?? 0),
  );
  return val;
});

Map<String, dynamic> _$RefreshCredentialToJson(_RefreshCredential instance) =>
    <String, dynamic>{
      'value': instance.value,
      'obtainedAt': instance.obtainedAt.toIso8601String(),
      'transport': _$RefreshTransportEnumMap[instance.transport]!,
      'name': instance.name,
      'path': instance.path,
      'absoluteExpiry': instance.absoluteExpiry?.toIso8601String(),
      'generation': instance.generation,
    };

const _$RefreshTransportEnumMap = {
  RefreshTransport.cookie: 'cookie',
  RefreshTransport.body: 'body',
};
