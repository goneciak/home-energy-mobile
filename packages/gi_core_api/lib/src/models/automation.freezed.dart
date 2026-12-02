// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'automation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Automation {

 String get id; String get name; bool get enabled;@JsonKey(fromJson: _triggerFromJson, toJson: _triggerToJson) AutomationTrigger get trigger; DateTime get createdAt; DateTime get updatedAt;@JsonKey(fromJson: _conditionsFromJson, toJson: _conditionsToJson) List<AutomationCondition> get conditions;@JsonKey(fromJson: _actionsFromJson, toJson: _actionsToJson) List<AutomationAction> get actions; int get cooldownSeconds; DateTime? get lastTriggeredAt;/// Error code of the last failed run (e.g. `HEATING_SUSPENDED`);
/// cleared when the rule is switched on again.
 String? get lastError; String? get createdById;/// The home the rule belongs to; `null` from a GI Core without homes.
 String? get homeId; List<AutomationExecution> get executions;
/// Create a copy of Automation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutomationCopyWith<Automation> get copyWith => _$AutomationCopyWithImpl<Automation>(this as Automation, _$identity);

  /// Serializes this Automation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Automation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Automation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.trigger, _this.trigger) || other.trigger == _this.trigger)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.conditions, _this.conditions)&&const DeepCollectionEquality().equals(other.actions, _this.actions)&&(identical(other.cooldownSeconds, _this.cooldownSeconds) || other.cooldownSeconds == _this.cooldownSeconds)&&(identical(other.lastTriggeredAt, _this.lastTriggeredAt) || other.lastTriggeredAt == _this.lastTriggeredAt)&&(identical(other.lastError, _this.lastError) || other.lastError == _this.lastError)&&(identical(other.createdById, _this.createdById) || other.createdById == _this.createdById)&&(identical(other.homeId, _this.homeId) || other.homeId == _this.homeId)&&const DeepCollectionEquality().equals(other.executions, _this.executions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Automation;
  return Object.hash(runtimeType,_this.id,_this.name,_this.enabled,_this.trigger,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.conditions),const DeepCollectionEquality().hash(_this.actions),_this.cooldownSeconds,_this.lastTriggeredAt,_this.lastError,_this.createdById,_this.homeId,const DeepCollectionEquality().hash(_this.executions));
}

@override
String toString() {
  final _this = this as Automation;
  return 'Automation(id: ${_this.id}, name: ${_this.name}, enabled: ${_this.enabled}, trigger: ${_this.trigger}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, conditions: ${_this.conditions}, actions: ${_this.actions}, cooldownSeconds: ${_this.cooldownSeconds}, lastTriggeredAt: ${_this.lastTriggeredAt}, lastError: ${_this.lastError}, createdById: ${_this.createdById}, homeId: ${_this.homeId}, executions: ${_this.executions})';
}


}

/// @nodoc
abstract mixin class $AutomationCopyWith<$Res>  {
  factory $AutomationCopyWith(Automation value, $Res Function(Automation) _then) = _$AutomationCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool enabled,@JsonKey(fromJson: _triggerFromJson, toJson: _triggerToJson) AutomationTrigger trigger, DateTime createdAt, DateTime updatedAt,@JsonKey(fromJson: _conditionsFromJson, toJson: _conditionsToJson) List<AutomationCondition> conditions,@JsonKey(fromJson: _actionsFromJson, toJson: _actionsToJson) List<AutomationAction> actions, int cooldownSeconds, DateTime? lastTriggeredAt, String? lastError, String? createdById, String? homeId, List<AutomationExecution> executions
});




}
/// @nodoc
class _$AutomationCopyWithImpl<$Res>
    implements $AutomationCopyWith<$Res> {
  _$AutomationCopyWithImpl(this._self, this._then);

  final Automation _self;
  final $Res Function(Automation) _then;

/// Create a copy of Automation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? enabled = null,Object? trigger = null,Object? createdAt = null,Object? updatedAt = null,Object? conditions = null,Object? actions = null,Object? cooldownSeconds = null,Object? lastTriggeredAt = freezed,Object? lastError = freezed,Object? createdById = freezed,Object? homeId = freezed,Object? executions = null,}) {
  return _then(Automation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as AutomationTrigger,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,conditions: null == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<AutomationCondition>,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as List<AutomationAction>,cooldownSeconds: null == cooldownSeconds ? _self.cooldownSeconds : cooldownSeconds // ignore: cast_nullable_to_non_nullable
as int,lastTriggeredAt: freezed == lastTriggeredAt ? _self.lastTriggeredAt : lastTriggeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,createdById: freezed == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String?,homeId: freezed == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String?,executions: null == executions ? _self.executions : executions // ignore: cast_nullable_to_non_nullable
as List<AutomationExecution>,
  ));
}

}


/// Adds pattern-matching-related methods to [Automation].
extension AutomationPatterns on Automation {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Automation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Automation() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Automation value)  $default,){
final _that = this;
switch (_that) {
case _Automation():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Automation value)?  $default,){
final _that = this;
switch (_that) {
case _Automation() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool enabled, @JsonKey(fromJson: _triggerFromJson, toJson: _triggerToJson)  AutomationTrigger trigger,  DateTime createdAt,  DateTime updatedAt, @JsonKey(fromJson: _conditionsFromJson, toJson: _conditionsToJson)  List<AutomationCondition> conditions, @JsonKey(fromJson: _actionsFromJson, toJson: _actionsToJson)  List<AutomationAction> actions,  int cooldownSeconds,  DateTime? lastTriggeredAt,  String? lastError,  String? createdById,  String? homeId,  List<AutomationExecution> executions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Automation() when $default != null:
return $default(_that.id,_that.name,_that.enabled,_that.trigger,_that.createdAt,_that.updatedAt,_that.conditions,_that.actions,_that.cooldownSeconds,_that.lastTriggeredAt,_that.lastError,_that.createdById,_that.homeId,_that.executions);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool enabled, @JsonKey(fromJson: _triggerFromJson, toJson: _triggerToJson)  AutomationTrigger trigger,  DateTime createdAt,  DateTime updatedAt, @JsonKey(fromJson: _conditionsFromJson, toJson: _conditionsToJson)  List<AutomationCondition> conditions, @JsonKey(fromJson: _actionsFromJson, toJson: _actionsToJson)  List<AutomationAction> actions,  int cooldownSeconds,  DateTime? lastTriggeredAt,  String? lastError,  String? createdById,  String? homeId,  List<AutomationExecution> executions)  $default,) {final _that = this;
switch (_that) {
case _Automation():
return $default(_that.id,_that.name,_that.enabled,_that.trigger,_that.createdAt,_that.updatedAt,_that.conditions,_that.actions,_that.cooldownSeconds,_that.lastTriggeredAt,_that.lastError,_that.createdById,_that.homeId,_that.executions);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool enabled, @JsonKey(fromJson: _triggerFromJson, toJson: _triggerToJson)  AutomationTrigger trigger,  DateTime createdAt,  DateTime updatedAt, @JsonKey(fromJson: _conditionsFromJson, toJson: _conditionsToJson)  List<AutomationCondition> conditions, @JsonKey(fromJson: _actionsFromJson, toJson: _actionsToJson)  List<AutomationAction> actions,  int cooldownSeconds,  DateTime? lastTriggeredAt,  String? lastError,  String? createdById,  String? homeId,  List<AutomationExecution> executions)?  $default,) {final _that = this;
switch (_that) {
case _Automation() when $default != null:
return $default(_that.id,_that.name,_that.enabled,_that.trigger,_that.createdAt,_that.updatedAt,_that.conditions,_that.actions,_that.cooldownSeconds,_that.lastTriggeredAt,_that.lastError,_that.createdById,_that.homeId,_that.executions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Automation implements Automation {
  const _Automation({required this.id, required this.name, required this.enabled, @JsonKey(fromJson: _triggerFromJson, toJson: _triggerToJson) required this.trigger, required this.createdAt, required this.updatedAt, @JsonKey(fromJson: _conditionsFromJson, toJson: _conditionsToJson)  List<AutomationCondition> conditions = const <AutomationCondition>[], @JsonKey(fromJson: _actionsFromJson, toJson: _actionsToJson)  List<AutomationAction> actions = const <AutomationAction>[], this.cooldownSeconds = 0, this.lastTriggeredAt, this.lastError, this.createdById, this.homeId,  List<AutomationExecution> executions = const <AutomationExecution>[]}): _conditions = conditions,_actions = actions,_executions = executions;
  factory _Automation.fromJson(Map<String, dynamic> json) => _$AutomationFromJson(json);

@override final  String id;
@override final  String name;
@override final  bool enabled;
@override@JsonKey(fromJson: _triggerFromJson, toJson: _triggerToJson) final  AutomationTrigger trigger;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
 final  List<AutomationCondition> _conditions;
@override@JsonKey(fromJson: _conditionsFromJson, toJson: _conditionsToJson) List<AutomationCondition> get conditions {
  if (_conditions is EqualUnmodifiableListView) return _conditions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conditions);
}

 final  List<AutomationAction> _actions;
@override@JsonKey(fromJson: _actionsFromJson, toJson: _actionsToJson) List<AutomationAction> get actions {
  if (_actions is EqualUnmodifiableListView) return _actions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_actions);
}

@override@JsonKey() final  int cooldownSeconds;
@override final  DateTime? lastTriggeredAt;
/// Error code of the last failed run (e.g. `HEATING_SUSPENDED`);
/// cleared when the rule is switched on again.
@override final  String? lastError;
@override final  String? createdById;
/// The home the rule belongs to; `null` from a GI Core without homes.
@override final  String? homeId;
 final  List<AutomationExecution> _executions;
@override@JsonKey() List<AutomationExecution> get executions {
  if (_executions is EqualUnmodifiableListView) return _executions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_executions);
}


/// Create a copy of Automation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutomationCopyWith<_Automation> get copyWith => __$AutomationCopyWithImpl<_Automation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AutomationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Automation&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.trigger, trigger) || other.trigger == trigger)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.conditions, _conditions)&&const DeepCollectionEquality().equals(other.actions, _actions)&&(identical(other.cooldownSeconds, cooldownSeconds) || other.cooldownSeconds == cooldownSeconds)&&(identical(other.lastTriggeredAt, lastTriggeredAt) || other.lastTriggeredAt == lastTriggeredAt)&&(identical(other.lastError, lastError) || other.lastError == lastError)&&(identical(other.createdById, createdById) || other.createdById == createdById)&&(identical(other.homeId, homeId) || other.homeId == homeId)&&const DeepCollectionEquality().equals(other.executions, _executions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,enabled,trigger,createdAt,updatedAt,const DeepCollectionEquality().hash(_conditions),const DeepCollectionEquality().hash(_actions),cooldownSeconds,lastTriggeredAt,lastError,createdById,homeId,const DeepCollectionEquality().hash(_executions));
}

@override
String toString() {
    return 'Automation(id: $id, name: $name, enabled: $enabled, trigger: $trigger, createdAt: $createdAt, updatedAt: $updatedAt, conditions: $conditions, actions: $actions, cooldownSeconds: $cooldownSeconds, lastTriggeredAt: $lastTriggeredAt, lastError: $lastError, createdById: $createdById, homeId: $homeId, executions: $executions)';
}


}

/// @nodoc
abstract mixin class _$AutomationCopyWith<$Res> implements $AutomationCopyWith<$Res> {
  factory _$AutomationCopyWith(_Automation value, $Res Function(_Automation) _then) = __$AutomationCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool enabled,@JsonKey(fromJson: _triggerFromJson, toJson: _triggerToJson) AutomationTrigger trigger, DateTime createdAt, DateTime updatedAt,@JsonKey(fromJson: _conditionsFromJson, toJson: _conditionsToJson) List<AutomationCondition> conditions,@JsonKey(fromJson: _actionsFromJson, toJson: _actionsToJson) List<AutomationAction> actions, int cooldownSeconds, DateTime? lastTriggeredAt, String? lastError, String? createdById, String? homeId, List<AutomationExecution> executions
});




}
/// @nodoc
class __$AutomationCopyWithImpl<$Res>
    implements _$AutomationCopyWith<$Res> {
  __$AutomationCopyWithImpl(this._self, this._then);

  final _Automation _self;
  final $Res Function(_Automation) _then;

/// Create a copy of Automation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? enabled = null,Object? trigger = null,Object? createdAt = null,Object? updatedAt = null,Object? conditions = null,Object? actions = null,Object? cooldownSeconds = null,Object? lastTriggeredAt = freezed,Object? lastError = freezed,Object? createdById = freezed,Object? homeId = freezed,Object? executions = null,}) {
  return _then(_Automation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,trigger: null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as AutomationTrigger,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,conditions: null == conditions ? _self._conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<AutomationCondition>,actions: null == actions ? _self._actions : actions // ignore: cast_nullable_to_non_nullable
as List<AutomationAction>,cooldownSeconds: null == cooldownSeconds ? _self.cooldownSeconds : cooldownSeconds // ignore: cast_nullable_to_non_nullable
as int,lastTriggeredAt: freezed == lastTriggeredAt ? _self.lastTriggeredAt : lastTriggeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String?,createdById: freezed == createdById ? _self.createdById : createdById // ignore: cast_nullable_to_non_nullable
as String?,homeId: freezed == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String?,executions: null == executions ? _self._executions : executions // ignore: cast_nullable_to_non_nullable
as List<AutomationExecution>,
  ));
}


}


/// @nodoc
mixin _$AutomationExecution {

 String get id;@JsonKey(unknownEnumValue: AutomationExecutionStatus.unknown) AutomationExecutionStatus get status; DateTime get startedAt; String? get ruleId; Map<String, dynamic> get triggerData; List<Map<String, dynamic>>? get actionData; String? get errorCode; DateTime? get finishedAt;
/// Create a copy of AutomationExecution
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutomationExecutionCopyWith<AutomationExecution> get copyWith => _$AutomationExecutionCopyWithImpl<AutomationExecution>(this as AutomationExecution, _$identity);

  /// Serializes this AutomationExecution to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AutomationExecution;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutomationExecution&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.ruleId, _this.ruleId) || other.ruleId == _this.ruleId)&&const DeepCollectionEquality().equals(other.triggerData, _this.triggerData)&&const DeepCollectionEquality().equals(other.actionData, _this.actionData)&&(identical(other.errorCode, _this.errorCode) || other.errorCode == _this.errorCode)&&(identical(other.finishedAt, _this.finishedAt) || other.finishedAt == _this.finishedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AutomationExecution;
  return Object.hash(runtimeType,_this.id,_this.status,_this.startedAt,_this.ruleId,const DeepCollectionEquality().hash(_this.triggerData),const DeepCollectionEquality().hash(_this.actionData),_this.errorCode,_this.finishedAt);
}

@override
String toString() {
  final _this = this as AutomationExecution;
  return 'AutomationExecution(id: ${_this.id}, status: ${_this.status}, startedAt: ${_this.startedAt}, ruleId: ${_this.ruleId}, triggerData: ${_this.triggerData}, actionData: ${_this.actionData}, errorCode: ${_this.errorCode}, finishedAt: ${_this.finishedAt})';
}


}

/// @nodoc
abstract mixin class $AutomationExecutionCopyWith<$Res>  {
  factory $AutomationExecutionCopyWith(AutomationExecution value, $Res Function(AutomationExecution) _then) = _$AutomationExecutionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: AutomationExecutionStatus.unknown) AutomationExecutionStatus status, DateTime startedAt, String? ruleId, Map<String, dynamic> triggerData, List<Map<String, dynamic>>? actionData, String? errorCode, DateTime? finishedAt
});




}
/// @nodoc
class _$AutomationExecutionCopyWithImpl<$Res>
    implements $AutomationExecutionCopyWith<$Res> {
  _$AutomationExecutionCopyWithImpl(this._self, this._then);

  final AutomationExecution _self;
  final $Res Function(AutomationExecution) _then;

/// Create a copy of AutomationExecution
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? startedAt = null,Object? ruleId = freezed,Object? triggerData = null,Object? actionData = freezed,Object? errorCode = freezed,Object? finishedAt = freezed,}) {
  return _then(AutomationExecution(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AutomationExecutionStatus,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,ruleId: freezed == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String?,triggerData: null == triggerData ? _self.triggerData : triggerData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,actionData: freezed == actionData ? _self.actionData : actionData // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AutomationExecution].
extension AutomationExecutionPatterns on AutomationExecution {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutomationExecution value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutomationExecution() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutomationExecution value)  $default,){
final _that = this;
switch (_that) {
case _AutomationExecution():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutomationExecution value)?  $default,){
final _that = this;
switch (_that) {
case _AutomationExecution() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: AutomationExecutionStatus.unknown)  AutomationExecutionStatus status,  DateTime startedAt,  String? ruleId,  Map<String, dynamic> triggerData,  List<Map<String, dynamic>>? actionData,  String? errorCode,  DateTime? finishedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutomationExecution() when $default != null:
return $default(_that.id,_that.status,_that.startedAt,_that.ruleId,_that.triggerData,_that.actionData,_that.errorCode,_that.finishedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: AutomationExecutionStatus.unknown)  AutomationExecutionStatus status,  DateTime startedAt,  String? ruleId,  Map<String, dynamic> triggerData,  List<Map<String, dynamic>>? actionData,  String? errorCode,  DateTime? finishedAt)  $default,) {final _that = this;
switch (_that) {
case _AutomationExecution():
return $default(_that.id,_that.status,_that.startedAt,_that.ruleId,_that.triggerData,_that.actionData,_that.errorCode,_that.finishedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: AutomationExecutionStatus.unknown)  AutomationExecutionStatus status,  DateTime startedAt,  String? ruleId,  Map<String, dynamic> triggerData,  List<Map<String, dynamic>>? actionData,  String? errorCode,  DateTime? finishedAt)?  $default,) {final _that = this;
switch (_that) {
case _AutomationExecution() when $default != null:
return $default(_that.id,_that.status,_that.startedAt,_that.ruleId,_that.triggerData,_that.actionData,_that.errorCode,_that.finishedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AutomationExecution implements AutomationExecution {
  const _AutomationExecution({required this.id, @JsonKey(unknownEnumValue: AutomationExecutionStatus.unknown) required this.status, required this.startedAt, this.ruleId,  Map<String, dynamic> triggerData = const <String, dynamic>{},  List<Map<String, dynamic>>? actionData, this.errorCode, this.finishedAt}): _triggerData = triggerData,_actionData = actionData;
  factory _AutomationExecution.fromJson(Map<String, dynamic> json) => _$AutomationExecutionFromJson(json);

@override final  String id;
@override@JsonKey(unknownEnumValue: AutomationExecutionStatus.unknown) final  AutomationExecutionStatus status;
@override final  DateTime startedAt;
@override final  String? ruleId;
 final  Map<String, dynamic> _triggerData;
@override@JsonKey() Map<String, dynamic> get triggerData {
  if (_triggerData is EqualUnmodifiableMapView) return _triggerData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_triggerData);
}

 final  List<Map<String, dynamic>>? _actionData;
@override List<Map<String, dynamic>>? get actionData {
  final value = _actionData;
  if (value == null) return null;
  if (_actionData is EqualUnmodifiableListView) return _actionData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? errorCode;
@override final  DateTime? finishedAt;

/// Create a copy of AutomationExecution
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutomationExecutionCopyWith<_AutomationExecution> get copyWith => __$AutomationExecutionCopyWithImpl<_AutomationExecution>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AutomationExecutionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutomationExecution&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.ruleId, ruleId) || other.ruleId == ruleId)&&const DeepCollectionEquality().equals(other.triggerData, _triggerData)&&const DeepCollectionEquality().equals(other.actionData, _actionData)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,startedAt,ruleId,const DeepCollectionEquality().hash(_triggerData),const DeepCollectionEquality().hash(_actionData),errorCode,finishedAt);
}

@override
String toString() {
    return 'AutomationExecution(id: $id, status: $status, startedAt: $startedAt, ruleId: $ruleId, triggerData: $triggerData, actionData: $actionData, errorCode: $errorCode, finishedAt: $finishedAt)';
}


}

/// @nodoc
abstract mixin class _$AutomationExecutionCopyWith<$Res> implements $AutomationExecutionCopyWith<$Res> {
  factory _$AutomationExecutionCopyWith(_AutomationExecution value, $Res Function(_AutomationExecution) _then) = __$AutomationExecutionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: AutomationExecutionStatus.unknown) AutomationExecutionStatus status, DateTime startedAt, String? ruleId, Map<String, dynamic> triggerData, List<Map<String, dynamic>>? actionData, String? errorCode, DateTime? finishedAt
});




}
/// @nodoc
class __$AutomationExecutionCopyWithImpl<$Res>
    implements _$AutomationExecutionCopyWith<$Res> {
  __$AutomationExecutionCopyWithImpl(this._self, this._then);

  final _AutomationExecution _self;
  final $Res Function(_AutomationExecution) _then;

/// Create a copy of AutomationExecution
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? startedAt = null,Object? ruleId = freezed,Object? triggerData = null,Object? actionData = freezed,Object? errorCode = freezed,Object? finishedAt = freezed,}) {
  return _then(_AutomationExecution(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AutomationExecutionStatus,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,ruleId: freezed == ruleId ? _self.ruleId : ruleId // ignore: cast_nullable_to_non_nullable
as String?,triggerData: null == triggerData ? _self._triggerData : triggerData // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,actionData: freezed == actionData ? _self._actionData : actionData // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String?,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$AutomationDeleteResult {

 bool get deleted;
/// Create a copy of AutomationDeleteResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutomationDeleteResultCopyWith<AutomationDeleteResult> get copyWith => _$AutomationDeleteResultCopyWithImpl<AutomationDeleteResult>(this as AutomationDeleteResult, _$identity);

  /// Serializes this AutomationDeleteResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AutomationDeleteResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutomationDeleteResult&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AutomationDeleteResult;
  return Object.hash(runtimeType,_this.deleted);
}

@override
String toString() {
  final _this = this as AutomationDeleteResult;
  return 'AutomationDeleteResult(deleted: ${_this.deleted})';
}


}

/// @nodoc
abstract mixin class $AutomationDeleteResultCopyWith<$Res>  {
  factory $AutomationDeleteResultCopyWith(AutomationDeleteResult value, $Res Function(AutomationDeleteResult) _then) = _$AutomationDeleteResultCopyWithImpl;
@useResult
$Res call({
 bool deleted
});




}
/// @nodoc
class _$AutomationDeleteResultCopyWithImpl<$Res>
    implements $AutomationDeleteResultCopyWith<$Res> {
  _$AutomationDeleteResultCopyWithImpl(this._self, this._then);

  final AutomationDeleteResult _self;
  final $Res Function(AutomationDeleteResult) _then;

/// Create a copy of AutomationDeleteResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deleted = null,}) {
  return _then(AutomationDeleteResult(
deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AutomationDeleteResult].
extension AutomationDeleteResultPatterns on AutomationDeleteResult {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutomationDeleteResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutomationDeleteResult() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutomationDeleteResult value)  $default,){
final _that = this;
switch (_that) {
case _AutomationDeleteResult():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutomationDeleteResult value)?  $default,){
final _that = this;
switch (_that) {
case _AutomationDeleteResult() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool deleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutomationDeleteResult() when $default != null:
return $default(_that.deleted);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool deleted)  $default,) {final _that = this;
switch (_that) {
case _AutomationDeleteResult():
return $default(_that.deleted);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool deleted)?  $default,) {final _that = this;
switch (_that) {
case _AutomationDeleteResult() when $default != null:
return $default(_that.deleted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AutomationDeleteResult implements AutomationDeleteResult {
  const _AutomationDeleteResult({required this.deleted});
  factory _AutomationDeleteResult.fromJson(Map<String, dynamic> json) => _$AutomationDeleteResultFromJson(json);

@override final  bool deleted;

/// Create a copy of AutomationDeleteResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutomationDeleteResultCopyWith<_AutomationDeleteResult> get copyWith => __$AutomationDeleteResultCopyWithImpl<_AutomationDeleteResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AutomationDeleteResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutomationDeleteResult&&(identical(other.deleted, deleted) || other.deleted == deleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,deleted);
}

@override
String toString() {
    return 'AutomationDeleteResult(deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class _$AutomationDeleteResultCopyWith<$Res> implements $AutomationDeleteResultCopyWith<$Res> {
  factory _$AutomationDeleteResultCopyWith(_AutomationDeleteResult value, $Res Function(_AutomationDeleteResult) _then) = __$AutomationDeleteResultCopyWithImpl;
@override @useResult
$Res call({
 bool deleted
});




}
/// @nodoc
class __$AutomationDeleteResultCopyWithImpl<$Res>
    implements _$AutomationDeleteResultCopyWith<$Res> {
  __$AutomationDeleteResultCopyWithImpl(this._self, this._then);

  final _AutomationDeleteResult _self;
  final $Res Function(_AutomationDeleteResult) _then;

/// Create a copy of AutomationDeleteResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deleted = null,}) {
  return _then(_AutomationDeleteResult(
deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
