import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';

/// Name and unit of a device entity, as known to the app.
typedef EntityInfo = ({String name, String? unit});

/// Looks up an entity by its id; `null` when it is not known.
typedef EntityLookup = EntityInfo? Function(String entityId);

/// Plain-language text of a rule (GI Core sends no summary): "Gdy …,
/// jeśli …, wtedy …". Any part this client does not know turns the whole
/// text into the custom-rule note, so it never claims more than it knows.
/// Targets resolve on the triggering device only; the text does not name a
/// device.
String describeAutomation(
  AppLocalizations l10n,
  Automation rule, {
  EntityLookup lookup = _noLookup,
}) {
  final trigger = rule.trigger;
  final conditions = rule.conditions;
  final actions = rule.actions;
  if (trigger is UnknownAutomationTrigger ||
      conditions.any((c) => c is UnknownAutomationCondition) ||
      actions.any((a) => a is UnknownAutomationAction) ||
      actions.isEmpty) {
    return l10n.automationCustomRule;
  }
  final when = switch (trigger) {
    EntityValueChangedTrigger(:final target) => l10n.automationTriggerChanged(
      _targetName(l10n, target, lookup),
    ),
    NumericThresholdTrigger(:final target, :final operator, :final threshold) =>
      l10n.automationTriggerThreshold(
        _targetName(l10n, target, lookup),
        _operatorWord(l10n, operator),
        _withUnit(threshold, _unitOf(target, lookup)),
      ),
    UnknownAutomationTrigger() => '',
  };
  final ifs = [
    for (final condition in conditions)
      if (condition is EntityCompareCondition)
        _condition(l10n, condition, lookup),
  ];
  final thens = [
    for (final action in actions)
      if (action is SetSwitchAction) _action(l10n, action, lookup),
  ].join(', ');
  return ifs.isEmpty
      ? l10n.automationDescribeWhenThen(when, thens)
      : l10n.automationDescribeWhenIfThen(when, ifs.join(', '), thens);
}

String _action(
  AppLocalizations l10n,
  SetSwitchAction action,
  EntityLookup lookup,
) {
  final name = _targetName(l10n, action.target, lookup);
  return action.state
      ? l10n.automationActionOn(name)
      : l10n.automationActionOff(name);
}

EntityInfo? _noLookup(String entityId) => null;

String _condition(
  AppLocalizations l10n,
  EntityCompareCondition condition,
  EntityLookup lookup,
) {
  final name = _targetName(l10n, condition.target, lookup);
  final value = condition.value;
  if (value is bool &&
      (condition.operator == AutomationOperator.eq ||
          condition.operator == AutomationOperator.ne)) {
    final on = (condition.operator == AutomationOperator.eq) == value;
    return on
        ? l10n.automationConditionOn(name)
        : l10n.automationConditionOff(name);
  }
  return l10n.automationConditionCompare(
    name,
    _operatorWord(l10n, condition.operator),
    value is num
        ? _withUnit(value, _unitOf(condition.target, lookup))
        : '$value',
  );
}

String _targetName(
  AppLocalizations l10n,
  AutomationTarget target,
  EntityLookup lookup,
) {
  final entityId = target.entityId;
  if (entityId != null) {
    return lookup(entityId)?.name ?? l10n.automationTargetUnknown;
  }
  final role = target.roleCode;
  if (role == null) return l10n.automationTargetUnknown;
  return switch (role) {
    'circulation_pump' => l10n.automationRoleCirculationPump,
    _ => role,
  };
}

String? _unitOf(AutomationTarget target, EntityLookup lookup) {
  final entityId = target.entityId;
  return entityId == null ? null : lookup(entityId)?.unit;
}

String _withUnit(num value, String? unit) {
  final text = value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();
  return unit == null || unit.isEmpty ? text : '$text $unit';
}

String _operatorWord(AppLocalizations l10n, AutomationOperator operator) =>
    switch (operator) {
      AutomationOperator.gt => l10n.automationOpGt,
      AutomationOperator.gte => l10n.automationOpGte,
      AutomationOperator.lt => l10n.automationOpLt,
      AutomationOperator.lte => l10n.automationOpLte,
      AutomationOperator.eq => l10n.automationOpEq,
      AutomationOperator.ne => l10n.automationOpNe,
      AutomationOperator.unknown => '?',
    };

/// A human-readable reason for a rule's `lastError` or an execution's
/// `errorCode`; never the raw code alone.
String automationErrorText(AppLocalizations l10n, String code) {
  if (code == GiErrorCodes.heatingSuspended) {
    return l10n.automationsErrorHeatingSuspended;
  }
  if (code == 'AUTOMATION_ENTITY_NOT_FOUND') {
    return l10n.automationsErrorEntityNotFound;
  }
  if (code == 'AUTOMATION_EXECUTION_FAILED') {
    return l10n.automationsErrorExecutionFailed;
  }
  if (code.startsWith('ESPHOME_')) return l10n.automationsErrorDevice;
  return l10n.automationsErrorOther;
}
