// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_events.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeviceEvent _$DeviceEventFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_DeviceEvent', json, ($checkedConvert) {
      final val = _DeviceEvent(
        id: $checkedConvert('id', (v) => v as String),
        sourceEventId: $checkedConvert('sourceEventId', (v) => v as String),
        deviceTimestampMs: $checkedConvert(
          'deviceTimestampMs',
          (v) => v as String,
        ),
        severity: $checkedConvert('severity', (v) => v as String),
        module: $checkedConvert('module', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        receivedAt: $checkedConvert(
          'receivedAt',
          (v) => DateTime.parse(v as String),
        ),
        payloadHex: $checkedConvert('payloadHex', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$DeviceEventToJson(_DeviceEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sourceEventId': instance.sourceEventId,
      'deviceTimestampMs': instance.deviceTimestampMs,
      'severity': instance.severity,
      'module': instance.module,
      'code': instance.code,
      'receivedAt': instance.receivedAt.toIso8601String(),
      'payloadHex': instance.payloadHex,
    };

_DeviceEvents _$DeviceEventsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_DeviceEvents', json, ($checkedConvert) {
      final val = _DeviceEvents(
        deviceId: $checkedConvert('deviceId', (v) => v as String),
        events: $checkedConvert(
          'events',
          (v) =>
              (v as List<dynamic>?)
                  ?.map((e) => DeviceEvent.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              const <DeviceEvent>[],
        ),
      );
      return val;
    });

Map<String, dynamic> _$DeviceEventsToJson(_DeviceEvents instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'events': instance.events.map((e) => e.toJson()).toList(),
    };
