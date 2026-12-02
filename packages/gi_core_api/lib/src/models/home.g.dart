// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HomeSummary _$HomeSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_HomeSummary', json, ($checkedConvert) {
      final val = _HomeSummary(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) =>
              $enumDecodeNullable(
                _$HomeRoleEnumMap,
                v,
                unknownValue: HomeRole.unknown,
              ) ??
              HomeRole.unknown,
        ),
      );
      return val;
    });

Map<String, dynamic> _$HomeSummaryToJson(_HomeSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'role': _$HomeRoleEnumMap[instance.role]!,
    };

const _$HomeRoleEnumMap = {
  HomeRole.owner: 'OWNER',
  HomeRole.member: 'MEMBER',
  HomeRole.viewer: 'VIEWER',
  HomeRole.service: 'SERVICE',
  HomeRole.unknown: 'UNKNOWN',
};
