// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'automation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Automation _$AutomationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_Automation', json, ($checkedConvert) {
  final val = _Automation(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    enabled: $checkedConvert('enabled', (v) => v as bool),
    trigger: $checkedConvert('trigger', (v) => _triggerFromJson(v)),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    updatedAt: $checkedConvert('updatedAt', (v) => DateTime.parse(v as String)),
    conditions: $checkedConvert(
      'conditions',
      (v) => v == null ? const <AutomationCondition>[] : _conditionsFromJson(v),
    ),
    actions: $checkedConvert(
      'actions',
      (v) => v == null ? const <AutomationAction>[] : _actionsFromJson(v),
    ),
    cooldownSeconds: $checkedConvert(
      'cooldownSeconds',
      (v) => (v as num?)?.toInt() ?? 0,
    ),
    lastTriggeredAt: $checkedConvert(
      'lastTriggeredAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lastError: $checkedConvert('lastError', (v) => v as String?),
    createdById: $checkedConvert('createdById', (v) => v as String?),
    homeId: $checkedConvert('homeId', (v) => v as String?),
    executions: $checkedConvert(
      'executions',
      (v) =>
          (v as List<dynamic>?)
              ?.map(
                (e) => AutomationExecution.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <AutomationExecution>[],
    ),
  );
  return val;
});

Map<String, dynamic> _$AutomationToJson(_Automation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'enabled': instance.enabled,
      'trigger': _triggerToJson(instance.trigger),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'conditions': _conditionsToJson(instance.conditions),
      'actions': _actionsToJson(instance.actions),
      'cooldownSeconds': instance.cooldownSeconds,
      'lastTriggeredAt': instance.lastTriggeredAt?.toIso8601String(),
      'lastError': instance.lastError,
      'createdById': instance.createdById,
      'homeId': instance.homeId,
      'executions': instance.executions.map((e) => e.toJson()).toList(),
    };

_AutomationExecution _$AutomationExecutionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_AutomationExecution', json, ($checkedConvert) {
  final val = _AutomationExecution(
    id: $checkedConvert('id', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$AutomationExecutionStatusEnumMap,
        v,
        unknownValue: AutomationExecutionStatus.unknown,
      ),
    ),
    startedAt: $checkedConvert('startedAt', (v) => DateTime.parse(v as String)),
    ruleId: $checkedConvert('ruleId', (v) => v as String?),
    triggerData: $checkedConvert(
      'triggerData',
      (v) => v as Map<String, dynamic>? ?? const <String, dynamic>{},
    ),
    actionData: $checkedConvert(
      'actionData',
      (v) =>
          (v as List<dynamic>?)?.map((e) => e as Map<String, dynamic>).toList(),
    ),
    errorCode: $checkedConvert('errorCode', (v) => v as String?),
    finishedAt: $checkedConvert(
      'finishedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$AutomationExecutionToJson(
  _AutomationExecution instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': _$AutomationExecutionStatusEnumMap[instance.status]!,
  'startedAt': instance.startedAt.toIso8601String(),
  'ruleId': instance.ruleId,
  'triggerData': instance.triggerData,
  'actionData': instance.actionData,
  'errorCode': instance.errorCode,
  'finishedAt': instance.finishedAt?.toIso8601String(),
};

const _$AutomationExecutionStatusEnumMap = {
  AutomationExecutionStatus.running: 'RUNNING',
  AutomationExecutionStatus.succeeded: 'SUCCEEDED',
  AutomationExecutionStatus.failed: 'FAILED',
  AutomationExecutionStatus.unknown: 'UNKNOWN',
};

_AutomationDeleteResult _$AutomationDeleteResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_AutomationDeleteResult', json, ($checkedConvert) {
  final val = _AutomationDeleteResult(
    deleted: $checkedConvert('deleted', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$AutomationDeleteResultToJson(
  _AutomationDeleteResult instance,
) => <String, dynamic>{'deleted': instance.deleted};
