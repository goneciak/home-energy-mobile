// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RegisterPushRequest _$RegisterPushRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_RegisterPushRequest', json, ($checkedConvert) {
      final val = _RegisterPushRequest(
        appInstallId: $checkedConvert('appInstallId', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(_$PushPlatformEnumMap, v),
        ),
        provider: $checkedConvert(
          'provider',
          (v) => $enumDecode(_$PushProviderEnumMap, v),
        ),
        token: $checkedConvert('token', (v) => v as String),
        appVersion: $checkedConvert('appVersion', (v) => v as String?),
        locale: $checkedConvert('locale', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$RegisterPushRequestToJson(
  _RegisterPushRequest instance,
) => <String, dynamic>{
  'appInstallId': instance.appInstallId,
  'platform': _$PushPlatformEnumMap[instance.platform]!,
  'provider': _$PushProviderEnumMap[instance.provider]!,
  'token': instance.token,
  'appVersion': ?instance.appVersion,
  'locale': ?instance.locale,
};

const _$PushPlatformEnumMap = {
  PushPlatform.ios: 'IOS',
  PushPlatform.android: 'ANDROID',
  PushPlatform.unknown: 'unknown',
};

const _$PushProviderEnumMap = {
  PushProvider.fcm: 'FCM',
  PushProvider.apns: 'APNS',
  PushProvider.test: 'TEST',
  PushProvider.unknown: 'unknown',
};

_PushInstallation _$PushInstallationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_PushInstallation', json, ($checkedConvert) {
      final val = _PushInstallation(
        id: $checkedConvert('id', (v) => v as String),
        appInstallId: $checkedConvert('appInstallId', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(
            _$PushPlatformEnumMap,
            v,
            unknownValue: PushPlatform.unknown,
          ),
        ),
        provider: $checkedConvert(
          'provider',
          (v) => $enumDecode(
            _$PushProviderEnumMap,
            v,
            unknownValue: PushProvider.unknown,
          ),
        ),
        lastSeenAt: $checkedConvert(
          'lastSeenAt',
          (v) => DateTime.parse(v as String),
        ),
        invalidated: $checkedConvert('invalidated', (v) => v as bool),
        appVersion: $checkedConvert('appVersion', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$PushInstallationToJson(_PushInstallation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'appInstallId': instance.appInstallId,
      'platform': _$PushPlatformEnumMap[instance.platform]!,
      'provider': _$PushProviderEnumMap[instance.provider]!,
      'lastSeenAt': instance.lastSeenAt.toIso8601String(),
      'invalidated': instance.invalidated,
      'appVersion': instance.appVersion,
    };

_PushTestResult _$PushTestResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_PushTestResult', json, ($checkedConvert) {
      final val = _PushTestResult(
        accepted: $checkedConvert('accepted', (v) => v as bool),
        providerMessageId: $checkedConvert(
          'providerMessageId',
          (v) => v as String?,
        ),
        error: $checkedConvert('error', (v) => v as String?),
        kind: $checkedConvert('kind', (v) => v as String?),
        hint: $checkedConvert('hint', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$PushTestResultToJson(_PushTestResult instance) =>
    <String, dynamic>{
      'accepted': instance.accepted,
      'providerMessageId': instance.providerMessageId,
      'error': instance.error,
      'kind': instance.kind,
      'hint': instance.hint,
    };
