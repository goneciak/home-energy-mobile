// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_members.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HomeMember _$HomeMemberFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_HomeMember', json, ($checkedConvert) {
      final val = _HomeMember(
        userId: $checkedConvert('userId', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String),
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
        firstName: $checkedConvert('firstName', (v) => v as String?),
        lastName: $checkedConvert('lastName', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$HomeMemberToJson(_HomeMember instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'email': instance.email,
      'role': _$HomeRoleEnumMap[instance.role]!,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
    };

const _$HomeRoleEnumMap = {
  HomeRole.owner: 'OWNER',
  HomeRole.member: 'MEMBER',
  HomeRole.viewer: 'VIEWER',
  HomeRole.service: 'SERVICE',
  HomeRole.unknown: 'UNKNOWN',
};

_AcceptedInvitation _$AcceptedInvitationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_AcceptedInvitation', json, ($checkedConvert) {
      final val = _AcceptedInvitation(
        homeId: $checkedConvert('homeId', (v) => v as String),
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

Map<String, dynamic> _$AcceptedInvitationToJson(_AcceptedInvitation instance) =>
    <String, dynamic>{
      'homeId': instance.homeId,
      'role': _$HomeRoleEnumMap[instance.role]!,
    };
