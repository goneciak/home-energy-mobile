import 'package:freezed_annotation/freezed_annotation.dart';

part 'automation.freezed.dart';
part 'automation.g.dart';

// Automation rules (`automations.service.ts`, `automation-definition.ts`).
// The backend publishes no response schema for them, so these models are
// hand-written from its source. Rule ids are cuids, NOT UUIDs: never pass
// one to a UUID validator. The trigger, condition and action vocabularies
// are open: an unknown `type` decodes to an `Unknown*` variant that carries
// the raw JSON and never throws.

/// Outcome of one rule execution.
@JsonEnum(fieldRename: FieldRename.screamingSnake)
enum AutomationExecutionStatus { running, succeeded, failed, unknown }

/// Comparison operator of a threshold trigger or a condition.
enum AutomationOperator {
  gt,
  gte,
  lt,
  lte,
  eq,
  ne,
  unknown;

  static AutomationOperator parse(Object? wire) {
    for (final operator in values) {
      if (operator != unknown && operator.name == wire) return operator;
    }
    return unknown;
  }
}

/// What a rule element refers to: exactly one of an entity id or a role code
/// (resolved on the triggering device only). Both are `null` only for
/// malformed data.
@immutable
final class AutomationTarget {
  const new({this.entityId, this.roleCode});

  factory fromJson(Map<String, dynamic> json) => AutomationTarget(
    entityId: json['entityId'] as String?,
    roleCode: json['roleCode'] as String?,
  );

  final String? entityId;
  final String? roleCode;

  Map<String, dynamic> toJson() => {
    if (entityId != null) 'entityId': entityId,
    if (roleCode != null) 'roleCode': roleCode,
  };

  @override
  bool operator ==(Object other) =>
      other is AutomationTarget &&
      other.entityId == entityId &&
      other.roleCode == roleCode;

  @override
  int get hashCode => Object.hash(entityId, roleCode);

  @override
  String toString() => 'AutomationTarget(${entityId ?? roleCode})';
}

/// The event that starts a rule.
@immutable
sealed class AutomationTrigger {
  const new();

  /// Tolerant: anything but the two known shapes becomes
  /// [UnknownAutomationTrigger].
  factory fromJson(Object? json) {
    if (json is Map<String, dynamic>) {
      final target = AutomationTarget.fromJson(json);
      switch (json['type']) {
        case 'entity_value_changed':
          return EntityValueChangedTrigger(target);
        case 'numeric_threshold':
          final threshold = json['threshold'];
          final operator = AutomationOperator.parse(json['operator']);
          if (threshold is num && operator != AutomationOperator.unknown) {
            return NumericThresholdTrigger(
              target: target,
              operator: operator,
              threshold: threshold,
            );
          }
      }
      return UnknownAutomationTrigger(json);
    }
    return const UnknownAutomationTrigger(<String, dynamic>{});
  }

  Map<String, dynamic> toJson();
}

/// Fires whenever the value of the entity changes.
@immutable
final class EntityValueChangedTrigger extends AutomationTrigger {
  const new(this.target);

  final AutomationTarget target;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'entity_value_changed',
    ...target.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is EntityValueChangedTrigger && other.target == target;

  @override
  int get hashCode => Object.hash('entity_value_changed', target);
}

/// Fires when a numeric entity value compares true against [threshold].
@immutable
final class NumericThresholdTrigger extends AutomationTrigger {
  const new({
    required this.target,
    required this.operator,
    required this.threshold,
  });

  final AutomationTarget target;
  final AutomationOperator operator;
  final num threshold;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'numeric_threshold',
    ...target.toJson(),
    'operator': operator.name,
    'threshold': threshold,
  };

  @override
  bool operator ==(Object other) =>
      other is NumericThresholdTrigger &&
      other.target == target &&
      other.operator == operator &&
      other.threshold == threshold;

  @override
  int get hashCode =>
      Object.hash('numeric_threshold', target, operator, threshold);
}

/// A trigger this client does not know; [raw] is the wire JSON.
@immutable
final class UnknownAutomationTrigger extends AutomationTrigger {
  const new(this.raw);

  final Map<String, dynamic> raw;

  @override
  Map<String, dynamic> toJson() => raw;

  @override
  bool operator ==(Object other) =>
      other is UnknownAutomationTrigger && _jsonEquals(other.raw, raw);

  @override
  int get hashCode => raw.length;
}

/// An extra check that must hold before the actions run.
@immutable
sealed class AutomationCondition {
  const new();

  factory fromJson(Object? json) {
    if (json is Map<String, dynamic>) {
      final operator = AutomationOperator.parse(json['operator']);
      final value = json['value'];
      if (json['type'] == 'entity_compare' &&
          operator != AutomationOperator.unknown &&
          (value is num || value is bool || value is String)) {
        return EntityCompareCondition(
          target: AutomationTarget.fromJson(json),
          operator: operator,
          value: value! as Object,
        );
      }
      return UnknownAutomationCondition(json);
    }
    return const UnknownAutomationCondition(<String, dynamic>{});
  }

  Map<String, dynamic> toJson();
}

/// Compares the current value of an entity with [value] (a number, a bool
/// or a string).
@immutable
final class EntityCompareCondition extends AutomationCondition {
  const new({
    required this.target,
    required this.operator,
    required this.value,
  });

  final AutomationTarget target;
  final AutomationOperator operator;
  final Object value;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'entity_compare',
    ...target.toJson(),
    'operator': operator.name,
    'value': value,
  };

  @override
  bool operator ==(Object other) =>
      other is EntityCompareCondition &&
      other.target == target &&
      other.operator == operator &&
      other.value == value;

  @override
  int get hashCode => Object.hash('entity_compare', target, operator, value);
}

/// A condition this client does not know; [raw] is the wire JSON.
@immutable
final class UnknownAutomationCondition extends AutomationCondition {
  const new(this.raw);

  final Map<String, dynamic> raw;

  @override
  Map<String, dynamic> toJson() => raw;

  @override
  bool operator ==(Object other) =>
      other is UnknownAutomationCondition && _jsonEquals(other.raw, raw);

  @override
  int get hashCode => raw.length;
}

/// What a rule does when it fires.
@immutable
sealed class AutomationAction {
  const new();

  factory fromJson(Object? json) {
    if (json is Map<String, dynamic>) {
      final state = json['state'];
      if (json['type'] == 'set_switch' && state is bool) {
        return SetSwitchAction(
          target: AutomationTarget.fromJson(json),
          state: state,
        );
      }
      return UnknownAutomationAction(json);
    }
    return const UnknownAutomationAction(<String, dynamic>{});
  }

  Map<String, dynamic> toJson();
}

/// Switches a relay on the triggering device on or off. This can switch
/// heating hardware.
@immutable
final class SetSwitchAction extends AutomationAction {
  const new({required this.target, required this.state});

  final AutomationTarget target;
  final bool state;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'set_switch',
    ...target.toJson(),
    'state': state,
  };

  @override
  bool operator ==(Object other) =>
      other is SetSwitchAction &&
      other.target == target &&
      other.state == state;

  @override
  int get hashCode => Object.hash('set_switch', target, state);
}

/// An action this client does not know; [raw] is the wire JSON.
@immutable
final class UnknownAutomationAction extends AutomationAction {
  const new(this.raw);

  final Map<String, dynamic> raw;

  @override
  Map<String, dynamic> toJson() => raw;

  @override
  bool operator ==(Object other) =>
      other is UnknownAutomationAction && _jsonEquals(other.raw, raw);

  @override
  int get hashCode => raw.length;
}

bool _jsonEquals(Object? a, Object? b) {
  if (a is Map && b is Map) {
    return a.length == b.length &&
        a.keys.every((k) => b.containsKey(k) && _jsonEquals(a[k], b[k]));
  }
  if (a is List && b is List) {
    return a.length == b.length &&
        Iterable<int>.generate(a.length).every((i) => _jsonEquals(a[i], b[i]));
  }
  return a == b;
}

AutomationTrigger _triggerFromJson(Object? json) =>
    AutomationTrigger.fromJson(json);

Map<String, dynamic> _triggerToJson(AutomationTrigger trigger) =>
    trigger.toJson();

List<AutomationCondition> _conditionsFromJson(Object? json) => [
  if (json is List)
    for (final item in json) AutomationCondition.fromJson(item),
];

List<Map<String, dynamic>> _conditionsToJson(
  List<AutomationCondition> conditions,
) => [for (final condition in conditions) condition.toJson()];

List<AutomationAction> _actionsFromJson(Object? json) => [
  if (json is List)
    for (final item in json) AutomationAction.fromJson(item),
];

List<Map<String, dynamic>> _actionsToJson(List<AutomationAction> actions) => [
  for (final action in actions) action.toJson(),
];

/// Element of `GET /automations` and the answer of
/// `PATCH /automations/:id/enabled` (which has no [executions]).
@freezed
abstract class Automation with _$Automation {
  const factory({
    required String id,
    required String name,
    required bool enabled,
    @JsonKey(fromJson: _triggerFromJson, toJson: _triggerToJson)
    required AutomationTrigger trigger,
    required DateTime createdAt,
    required DateTime updatedAt,
    @JsonKey(fromJson: _conditionsFromJson, toJson: _conditionsToJson)
    @Default(<AutomationCondition>[])
    List<AutomationCondition> conditions,
    @JsonKey(fromJson: _actionsFromJson, toJson: _actionsToJson)
    @Default(<AutomationAction>[])
    List<AutomationAction> actions,
    @Default(0) int cooldownSeconds,
    DateTime? lastTriggeredAt,

    /// Error code of the last failed run (e.g. `HEATING_SUSPENDED`);
    /// cleared when the rule is switched on again.
    String? lastError,
    String? createdById,

    /// The home the rule belongs to; `null` from a GI Core without homes.
    String? homeId,
    @Default(<AutomationExecution>[]) List<AutomationExecution> executions,
  }) = _Automation;

  factory fromJson(Map<String, dynamic> json) => _$AutomationFromJson(json);
}

/// One run of a rule. `SUCCEEDED` on a GI Edge device means "requested",
/// never "the relay switched".
@freezed
abstract class AutomationExecution with _$AutomationExecution {
  const factory({
    required String id,
    @JsonKey(unknownEnumValue: AutomationExecutionStatus.unknown)
    required AutomationExecutionStatus status,
    required DateTime startedAt,
    String? ruleId,
    @Default(<String, dynamic>{}) Map<String, dynamic> triggerData,
    List<Map<String, dynamic>>? actionData,
    String? errorCode,
    DateTime? finishedAt,
  }) = _AutomationExecution;

  factory fromJson(Map<String, dynamic> json) =>
      _$AutomationExecutionFromJson(json);
}

/// Answer of `DELETE /automations/:id`.
@freezed
abstract class AutomationDeleteResult with _$AutomationDeleteResult {
  const factory({required bool deleted}) = _AutomationDeleteResult;

  factory fromJson(Map<String, dynamic> json) =>
      _$AutomationDeleteResultFromJson(json);
}
