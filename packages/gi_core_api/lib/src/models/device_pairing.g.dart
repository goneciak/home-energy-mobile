// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_pairing.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DevicePairing _$DevicePairingFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_DevicePairing', json, ($checkedConvert) {
      final val = _DevicePairing(
        pairingId: $checkedConvert('pairingId', (v) => v as String),
        homeId: $checkedConvert('homeId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        state: $checkedConvert(
          'state',
          (v) =>
              $enumDecodeNullable(
                _$PairingStateEnumMap,
                v,
                unknownValue: PairingState.unknown,
              ) ??
              PairingState.unknown,
        ),
        deviceId: $checkedConvert('deviceId', (v) => v as String?),
        failureCode: $checkedConvert('failureCode', (v) => v as String?),
        deviceType: $checkedConvert('deviceType', (v) => v as String? ?? ''),
        deviceLabel: $checkedConvert('deviceLabel', (v) => v as String? ?? ''),
      );
      return val;
    });

Map<String, dynamic> _$DevicePairingToJson(_DevicePairing instance) =>
    <String, dynamic>{
      'pairingId': instance.pairingId,
      'homeId': instance.homeId,
      'name': instance.name,
      'state': _$PairingStateEnumMap[instance.state]!,
      'deviceId': instance.deviceId,
      'failureCode': instance.failureCode,
      'deviceType': instance.deviceType,
      'deviceLabel': instance.deviceLabel,
    };

const _$PairingStateEnumMap = {
  PairingState.awaitingConfirm: 'AWAITING_CONFIRM',
  PairingState.completing: 'COMPLETING',
  PairingState.completed: 'COMPLETED',
  PairingState.failed: 'FAILED',
  PairingState.cancelled: 'CANCELLED',
  PairingState.unknown: 'UNKNOWN',
};

_DeviceUnpairResult _$DeviceUnpairResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_DeviceUnpairResult', json, ($checkedConvert) {
      final val = _DeviceUnpairResult(
        deviceId: $checkedConvert('deviceId', (v) => v as String),
        unpaired: $checkedConvert('unpaired', (v) => v as bool),
        cloudIdentityRevoked: $checkedConvert(
          'cloudIdentityRevoked',
          (v) => v as bool,
        ),
      );
      return val;
    });

Map<String, dynamic> _$DeviceUnpairResultToJson(_DeviceUnpairResult instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'unpaired': instance.unpaired,
      'cloudIdentityRevoked': instance.cloudIdentityRevoked,
    };
