// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'boiler_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BoilerConfig {

 String get deviceId; String? get homeId;/// Whether the device publishes `config.revision` at all.
 bool get supported; String? get mode; String? get notice; int? get revision; DateTime? get syncedAt;/// Latest `config.*` reading younger than 2 minutes.
 bool get deviceOnline; BoilerStrategy? get strategy; List<BoilerConfigField> get fields;/// Settings that cannot be changed through the API.
@JsonKey(fromJson: BoilerNotRemote.parse, toJson: BoilerNotRemote.encode) BoilerNotRemote get notRemote;/// `diag.*` readings without the prefix (`supervisor_level`, `armed`).
 Map<String, Object?> get diagnostics; BoilerWeather? get weather;
/// Create a copy of BoilerConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoilerConfigCopyWith<BoilerConfig> get copyWith => _$BoilerConfigCopyWithImpl<BoilerConfig>(this as BoilerConfig, _$identity);

  /// Serializes this BoilerConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BoilerConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BoilerConfig&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.homeId, _this.homeId) || other.homeId == _this.homeId)&&(identical(other.supported, _this.supported) || other.supported == _this.supported)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.notice, _this.notice) || other.notice == _this.notice)&&(identical(other.revision, _this.revision) || other.revision == _this.revision)&&(identical(other.syncedAt, _this.syncedAt) || other.syncedAt == _this.syncedAt)&&(identical(other.deviceOnline, _this.deviceOnline) || other.deviceOnline == _this.deviceOnline)&&(identical(other.strategy, _this.strategy) || other.strategy == _this.strategy)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&(identical(other.notRemote, _this.notRemote) || other.notRemote == _this.notRemote)&&const DeepCollectionEquality().equals(other.diagnostics, _this.diagnostics)&&(identical(other.weather, _this.weather) || other.weather == _this.weather));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BoilerConfig;
  return Object.hash(runtimeType,_this.deviceId,_this.homeId,_this.supported,_this.mode,_this.notice,_this.revision,_this.syncedAt,_this.deviceOnline,_this.strategy,const DeepCollectionEquality().hash(_this.fields),_this.notRemote,const DeepCollectionEquality().hash(_this.diagnostics),_this.weather);
}

@override
String toString() {
  final _this = this as BoilerConfig;
  return 'BoilerConfig(deviceId: ${_this.deviceId}, homeId: ${_this.homeId}, supported: ${_this.supported}, mode: ${_this.mode}, notice: ${_this.notice}, revision: ${_this.revision}, syncedAt: ${_this.syncedAt}, deviceOnline: ${_this.deviceOnline}, strategy: ${_this.strategy}, fields: ${_this.fields}, notRemote: ${_this.notRemote}, diagnostics: ${_this.diagnostics}, weather: ${_this.weather})';
}


}

/// @nodoc
abstract mixin class $BoilerConfigCopyWith<$Res>  {
  factory $BoilerConfigCopyWith(BoilerConfig value, $Res Function(BoilerConfig) _then) = _$BoilerConfigCopyWithImpl;
@useResult
$Res call({
 String deviceId, String? homeId, bool supported, String? mode, String? notice, int? revision, DateTime? syncedAt, bool deviceOnline, BoilerStrategy? strategy, List<BoilerConfigField> fields,@JsonKey(fromJson: BoilerNotRemote.parse, toJson: BoilerNotRemote.encode) BoilerNotRemote notRemote, Map<String, Object?> diagnostics, BoilerWeather? weather
});


$BoilerStrategyCopyWith<$Res>? get strategy;$BoilerWeatherCopyWith<$Res>? get weather;

}
/// @nodoc
class _$BoilerConfigCopyWithImpl<$Res>
    implements $BoilerConfigCopyWith<$Res> {
  _$BoilerConfigCopyWithImpl(this._self, this._then);

  final BoilerConfig _self;
  final $Res Function(BoilerConfig) _then;

/// Create a copy of BoilerConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceId = null,Object? homeId = freezed,Object? supported = null,Object? mode = freezed,Object? notice = freezed,Object? revision = freezed,Object? syncedAt = freezed,Object? deviceOnline = null,Object? strategy = freezed,Object? fields = null,Object? notRemote = null,Object? diagnostics = null,Object? weather = freezed,}) {
  return _then(BoilerConfig(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,homeId: freezed == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String?,supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as String?,revision: freezed == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int?,syncedAt: freezed == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deviceOnline: null == deviceOnline ? _self.deviceOnline : deviceOnline // ignore: cast_nullable_to_non_nullable
as bool,strategy: freezed == strategy ? _self.strategy : strategy // ignore: cast_nullable_to_non_nullable
as BoilerStrategy?,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<BoilerConfigField>,notRemote: null == notRemote ? _self.notRemote : notRemote // ignore: cast_nullable_to_non_nullable
as BoilerNotRemote,diagnostics: null == diagnostics ? _self.diagnostics : diagnostics // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,weather: freezed == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as BoilerWeather?,
  ));
}
/// Create a copy of BoilerConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoilerStrategyCopyWith<$Res>? get strategy {
    if (_self.strategy == null) {
    return null;
  }

  return $BoilerStrategyCopyWith<$Res>(_self.strategy!, (value) {
    return _then(_self.copyWith(strategy: value));
  });
}/// Create a copy of BoilerConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoilerWeatherCopyWith<$Res>? get weather {
    if (_self.weather == null) {
    return null;
  }

  return $BoilerWeatherCopyWith<$Res>(_self.weather!, (value) {
    return _then(_self.copyWith(weather: value));
  });
}
}


/// Adds pattern-matching-related methods to [BoilerConfig].
extension BoilerConfigPatterns on BoilerConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BoilerConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BoilerConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BoilerConfig value)  $default,){
final _that = this;
switch (_that) {
case _BoilerConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BoilerConfig value)?  $default,){
final _that = this;
switch (_that) {
case _BoilerConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String deviceId,  String? homeId,  bool supported,  String? mode,  String? notice,  int? revision,  DateTime? syncedAt,  bool deviceOnline,  BoilerStrategy? strategy,  List<BoilerConfigField> fields, @JsonKey(fromJson: BoilerNotRemote.parse, toJson: BoilerNotRemote.encode)  BoilerNotRemote notRemote,  Map<String, Object?> diagnostics,  BoilerWeather? weather)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BoilerConfig() when $default != null:
return $default(_that.deviceId,_that.homeId,_that.supported,_that.mode,_that.notice,_that.revision,_that.syncedAt,_that.deviceOnline,_that.strategy,_that.fields,_that.notRemote,_that.diagnostics,_that.weather);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String deviceId,  String? homeId,  bool supported,  String? mode,  String? notice,  int? revision,  DateTime? syncedAt,  bool deviceOnline,  BoilerStrategy? strategy,  List<BoilerConfigField> fields, @JsonKey(fromJson: BoilerNotRemote.parse, toJson: BoilerNotRemote.encode)  BoilerNotRemote notRemote,  Map<String, Object?> diagnostics,  BoilerWeather? weather)  $default,) {final _that = this;
switch (_that) {
case _BoilerConfig():
return $default(_that.deviceId,_that.homeId,_that.supported,_that.mode,_that.notice,_that.revision,_that.syncedAt,_that.deviceOnline,_that.strategy,_that.fields,_that.notRemote,_that.diagnostics,_that.weather);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String deviceId,  String? homeId,  bool supported,  String? mode,  String? notice,  int? revision,  DateTime? syncedAt,  bool deviceOnline,  BoilerStrategy? strategy,  List<BoilerConfigField> fields, @JsonKey(fromJson: BoilerNotRemote.parse, toJson: BoilerNotRemote.encode)  BoilerNotRemote notRemote,  Map<String, Object?> diagnostics,  BoilerWeather? weather)?  $default,) {final _that = this;
switch (_that) {
case _BoilerConfig() when $default != null:
return $default(_that.deviceId,_that.homeId,_that.supported,_that.mode,_that.notice,_that.revision,_that.syncedAt,_that.deviceOnline,_that.strategy,_that.fields,_that.notRemote,_that.diagnostics,_that.weather);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BoilerConfig extends BoilerConfig {
  const _BoilerConfig({required this.deviceId, this.homeId, this.supported = false, this.mode, this.notice, this.revision, this.syncedAt, this.deviceOnline = false, this.strategy,  List<BoilerConfigField> fields = const <BoilerConfigField>[], @JsonKey(fromJson: BoilerNotRemote.parse, toJson: BoilerNotRemote.encode) this.notRemote = const BoilerNotRemote(),  Map<String, Object?> diagnostics = const <String, Object?>{}, this.weather}): _fields = fields,_diagnostics = diagnostics,super._();
  factory _BoilerConfig.fromJson(Map<String, dynamic> json) => _$BoilerConfigFromJson(json);

@override final  String deviceId;
@override final  String? homeId;
/// Whether the device publishes `config.revision` at all.
@override@JsonKey() final  bool supported;
@override final  String? mode;
@override final  String? notice;
@override final  int? revision;
@override final  DateTime? syncedAt;
/// Latest `config.*` reading younger than 2 minutes.
@override@JsonKey() final  bool deviceOnline;
@override final  BoilerStrategy? strategy;
 final  List<BoilerConfigField> _fields;
@override@JsonKey() List<BoilerConfigField> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}

/// Settings that cannot be changed through the API.
@override@JsonKey(fromJson: BoilerNotRemote.parse, toJson: BoilerNotRemote.encode) final  BoilerNotRemote notRemote;
/// `diag.*` readings without the prefix (`supervisor_level`, `armed`).
 final  Map<String, Object?> _diagnostics;
/// `diag.*` readings without the prefix (`supervisor_level`, `armed`).
@override@JsonKey() Map<String, Object?> get diagnostics {
  if (_diagnostics is EqualUnmodifiableMapView) return _diagnostics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_diagnostics);
}

@override final  BoilerWeather? weather;

/// Create a copy of BoilerConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoilerConfigCopyWith<_BoilerConfig> get copyWith => __$BoilerConfigCopyWithImpl<_BoilerConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BoilerConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BoilerConfig&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.homeId, homeId) || other.homeId == homeId)&&(identical(other.supported, supported) || other.supported == supported)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt)&&(identical(other.deviceOnline, deviceOnline) || other.deviceOnline == deviceOnline)&&(identical(other.strategy, strategy) || other.strategy == strategy)&&const DeepCollectionEquality().equals(other.fields, _fields)&&(identical(other.notRemote, notRemote) || other.notRemote == notRemote)&&const DeepCollectionEquality().equals(other.diagnostics, _diagnostics)&&(identical(other.weather, weather) || other.weather == weather));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,deviceId,homeId,supported,mode,notice,revision,syncedAt,deviceOnline,strategy,const DeepCollectionEquality().hash(_fields),notRemote,const DeepCollectionEquality().hash(_diagnostics),weather);
}

@override
String toString() {
    return 'BoilerConfig(deviceId: $deviceId, homeId: $homeId, supported: $supported, mode: $mode, notice: $notice, revision: $revision, syncedAt: $syncedAt, deviceOnline: $deviceOnline, strategy: $strategy, fields: $fields, notRemote: $notRemote, diagnostics: $diagnostics, weather: $weather)';
}


}

/// @nodoc
abstract mixin class _$BoilerConfigCopyWith<$Res> implements $BoilerConfigCopyWith<$Res> {
  factory _$BoilerConfigCopyWith(_BoilerConfig value, $Res Function(_BoilerConfig) _then) = __$BoilerConfigCopyWithImpl;
@override @useResult
$Res call({
 String deviceId, String? homeId, bool supported, String? mode, String? notice, int? revision, DateTime? syncedAt, bool deviceOnline, BoilerStrategy? strategy, List<BoilerConfigField> fields,@JsonKey(fromJson: BoilerNotRemote.parse, toJson: BoilerNotRemote.encode) BoilerNotRemote notRemote, Map<String, Object?> diagnostics, BoilerWeather? weather
});


@override $BoilerStrategyCopyWith<$Res>? get strategy;@override $BoilerWeatherCopyWith<$Res>? get weather;

}
/// @nodoc
class __$BoilerConfigCopyWithImpl<$Res>
    implements _$BoilerConfigCopyWith<$Res> {
  __$BoilerConfigCopyWithImpl(this._self, this._then);

  final _BoilerConfig _self;
  final $Res Function(_BoilerConfig) _then;

/// Create a copy of BoilerConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceId = null,Object? homeId = freezed,Object? supported = null,Object? mode = freezed,Object? notice = freezed,Object? revision = freezed,Object? syncedAt = freezed,Object? deviceOnline = null,Object? strategy = freezed,Object? fields = null,Object? notRemote = null,Object? diagnostics = null,Object? weather = freezed,}) {
  return _then(_BoilerConfig(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,homeId: freezed == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String?,supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as String?,revision: freezed == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int?,syncedAt: freezed == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deviceOnline: null == deviceOnline ? _self.deviceOnline : deviceOnline // ignore: cast_nullable_to_non_nullable
as bool,strategy: freezed == strategy ? _self.strategy : strategy // ignore: cast_nullable_to_non_nullable
as BoilerStrategy?,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<BoilerConfigField>,notRemote: null == notRemote ? _self.notRemote : notRemote // ignore: cast_nullable_to_non_nullable
as BoilerNotRemote,diagnostics: null == diagnostics ? _self._diagnostics : diagnostics // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,weather: freezed == weather ? _self.weather : weather // ignore: cast_nullable_to_non_nullable
as BoilerWeather?,
  ));
}

/// Create a copy of BoilerConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoilerStrategyCopyWith<$Res>? get strategy {
    if (_self.strategy == null) {
    return null;
  }

  return $BoilerStrategyCopyWith<$Res>(_self.strategy!, (value) {
    return _then(_self.copyWith(strategy: value));
  });
}/// Create a copy of BoilerConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BoilerWeatherCopyWith<$Res>? get weather {
    if (_self.weather == null) {
    return null;
  }

  return $BoilerWeatherCopyWith<$Res>(_self.weather!, (value) {
    return _then(_self.copyWith(weather: value));
  });
}
}


/// @nodoc
mixin _$BoilerConfigField {

 String get key; String? get label; String? get group;/// `USER`, `ADVANCED` or `READONLY`.
 String? get tier; String? get unit; String? get description; double? get min; double? get max; double? get step; List<Object?>? get options; double? get applied; DateTime? get appliedAt;/// Write bookkeeping of the settings screen of the web panel; unused.
 double? get requested; String? get status; String? get rejectReason; bool get writable;
/// Create a copy of BoilerConfigField
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoilerConfigFieldCopyWith<BoilerConfigField> get copyWith => _$BoilerConfigFieldCopyWithImpl<BoilerConfigField>(this as BoilerConfigField, _$identity);

  /// Serializes this BoilerConfigField to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BoilerConfigField;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BoilerConfigField&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.min, _this.min) || other.min == _this.min)&&(identical(other.max, _this.max) || other.max == _this.max)&&(identical(other.step, _this.step) || other.step == _this.step)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.applied, _this.applied) || other.applied == _this.applied)&&(identical(other.appliedAt, _this.appliedAt) || other.appliedAt == _this.appliedAt)&&(identical(other.requested, _this.requested) || other.requested == _this.requested)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.rejectReason, _this.rejectReason) || other.rejectReason == _this.rejectReason)&&(identical(other.writable, _this.writable) || other.writable == _this.writable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BoilerConfigField;
  return Object.hash(runtimeType,_this.key,_this.label,_this.group,_this.tier,_this.unit,_this.description,_this.min,_this.max,_this.step,const DeepCollectionEquality().hash(_this.options),_this.applied,_this.appliedAt,_this.requested,_this.status,_this.rejectReason,_this.writable);
}

@override
String toString() {
  final _this = this as BoilerConfigField;
  return 'BoilerConfigField(key: ${_this.key}, label: ${_this.label}, group: ${_this.group}, tier: ${_this.tier}, unit: ${_this.unit}, description: ${_this.description}, min: ${_this.min}, max: ${_this.max}, step: ${_this.step}, options: ${_this.options}, applied: ${_this.applied}, appliedAt: ${_this.appliedAt}, requested: ${_this.requested}, status: ${_this.status}, rejectReason: ${_this.rejectReason}, writable: ${_this.writable})';
}


}

/// @nodoc
abstract mixin class $BoilerConfigFieldCopyWith<$Res>  {
  factory $BoilerConfigFieldCopyWith(BoilerConfigField value, $Res Function(BoilerConfigField) _then) = _$BoilerConfigFieldCopyWithImpl;
@useResult
$Res call({
 String key, String? label, String? group, String? tier, String? unit, String? description, double? min, double? max, double? step, List<Object?>? options, double? applied, DateTime? appliedAt, double? requested, String? status, String? rejectReason, bool writable
});




}
/// @nodoc
class _$BoilerConfigFieldCopyWithImpl<$Res>
    implements $BoilerConfigFieldCopyWith<$Res> {
  _$BoilerConfigFieldCopyWithImpl(this._self, this._then);

  final BoilerConfigField _self;
  final $Res Function(BoilerConfigField) _then;

/// Create a copy of BoilerConfigField
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? label = freezed,Object? group = freezed,Object? tier = freezed,Object? unit = freezed,Object? description = freezed,Object? min = freezed,Object? max = freezed,Object? step = freezed,Object? options = freezed,Object? applied = freezed,Object? appliedAt = freezed,Object? requested = freezed,Object? status = freezed,Object? rejectReason = freezed,Object? writable = null,}) {
  return _then(BoilerConfigField(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String?,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as double?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as double?,step: freezed == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as double?,options: freezed == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<Object?>?,applied: freezed == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as double?,appliedAt: freezed == appliedAt ? _self.appliedAt : appliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,requested: freezed == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as double?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,rejectReason: freezed == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String?,writable: null == writable ? _self.writable : writable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BoilerConfigField].
extension BoilerConfigFieldPatterns on BoilerConfigField {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BoilerConfigField value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BoilerConfigField() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BoilerConfigField value)  $default,){
final _that = this;
switch (_that) {
case _BoilerConfigField():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BoilerConfigField value)?  $default,){
final _that = this;
switch (_that) {
case _BoilerConfigField() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String? label,  String? group,  String? tier,  String? unit,  String? description,  double? min,  double? max,  double? step,  List<Object?>? options,  double? applied,  DateTime? appliedAt,  double? requested,  String? status,  String? rejectReason,  bool writable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BoilerConfigField() when $default != null:
return $default(_that.key,_that.label,_that.group,_that.tier,_that.unit,_that.description,_that.min,_that.max,_that.step,_that.options,_that.applied,_that.appliedAt,_that.requested,_that.status,_that.rejectReason,_that.writable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String? label,  String? group,  String? tier,  String? unit,  String? description,  double? min,  double? max,  double? step,  List<Object?>? options,  double? applied,  DateTime? appliedAt,  double? requested,  String? status,  String? rejectReason,  bool writable)  $default,) {final _that = this;
switch (_that) {
case _BoilerConfigField():
return $default(_that.key,_that.label,_that.group,_that.tier,_that.unit,_that.description,_that.min,_that.max,_that.step,_that.options,_that.applied,_that.appliedAt,_that.requested,_that.status,_that.rejectReason,_that.writable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String? label,  String? group,  String? tier,  String? unit,  String? description,  double? min,  double? max,  double? step,  List<Object?>? options,  double? applied,  DateTime? appliedAt,  double? requested,  String? status,  String? rejectReason,  bool writable)?  $default,) {final _that = this;
switch (_that) {
case _BoilerConfigField() when $default != null:
return $default(_that.key,_that.label,_that.group,_that.tier,_that.unit,_that.description,_that.min,_that.max,_that.step,_that.options,_that.applied,_that.appliedAt,_that.requested,_that.status,_that.rejectReason,_that.writable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BoilerConfigField implements BoilerConfigField {
  const _BoilerConfigField({required this.key, this.label, this.group, this.tier, this.unit, this.description, this.min, this.max, this.step,  List<Object?>? options, this.applied, this.appliedAt, this.requested, this.status, this.rejectReason, this.writable = false}): _options = options;
  factory _BoilerConfigField.fromJson(Map<String, dynamic> json) => _$BoilerConfigFieldFromJson(json);

@override final  String key;
@override final  String? label;
@override final  String? group;
/// `USER`, `ADVANCED` or `READONLY`.
@override final  String? tier;
@override final  String? unit;
@override final  String? description;
@override final  double? min;
@override final  double? max;
@override final  double? step;
 final  List<Object?>? _options;
@override List<Object?>? get options {
  final value = _options;
  if (value == null) return null;
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  double? applied;
@override final  DateTime? appliedAt;
/// Write bookkeeping of the settings screen of the web panel; unused.
@override final  double? requested;
@override final  String? status;
@override final  String? rejectReason;
@override@JsonKey() final  bool writable;

/// Create a copy of BoilerConfigField
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoilerConfigFieldCopyWith<_BoilerConfigField> get copyWith => __$BoilerConfigFieldCopyWithImpl<_BoilerConfigField>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BoilerConfigFieldToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BoilerConfigField&&(identical(other.key, key) || other.key == key)&&(identical(other.label, label) || other.label == label)&&(identical(other.group, group) || other.group == group)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.description, description) || other.description == description)&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max)&&(identical(other.step, step) || other.step == step)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.applied, applied) || other.applied == applied)&&(identical(other.appliedAt, appliedAt) || other.appliedAt == appliedAt)&&(identical(other.requested, requested) || other.requested == requested)&&(identical(other.status, status) || other.status == status)&&(identical(other.rejectReason, rejectReason) || other.rejectReason == rejectReason)&&(identical(other.writable, writable) || other.writable == writable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,label,group,tier,unit,description,min,max,step,const DeepCollectionEquality().hash(_options),applied,appliedAt,requested,status,rejectReason,writable);
}

@override
String toString() {
    return 'BoilerConfigField(key: $key, label: $label, group: $group, tier: $tier, unit: $unit, description: $description, min: $min, max: $max, step: $step, options: $options, applied: $applied, appliedAt: $appliedAt, requested: $requested, status: $status, rejectReason: $rejectReason, writable: $writable)';
}


}

/// @nodoc
abstract mixin class _$BoilerConfigFieldCopyWith<$Res> implements $BoilerConfigFieldCopyWith<$Res> {
  factory _$BoilerConfigFieldCopyWith(_BoilerConfigField value, $Res Function(_BoilerConfigField) _then) = __$BoilerConfigFieldCopyWithImpl;
@override @useResult
$Res call({
 String key, String? label, String? group, String? tier, String? unit, String? description, double? min, double? max, double? step, List<Object?>? options, double? applied, DateTime? appliedAt, double? requested, String? status, String? rejectReason, bool writable
});




}
/// @nodoc
class __$BoilerConfigFieldCopyWithImpl<$Res>
    implements _$BoilerConfigFieldCopyWith<$Res> {
  __$BoilerConfigFieldCopyWithImpl(this._self, this._then);

  final _BoilerConfigField _self;
  final $Res Function(_BoilerConfigField) _then;

/// Create a copy of BoilerConfigField
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? label = freezed,Object? group = freezed,Object? tier = freezed,Object? unit = freezed,Object? description = freezed,Object? min = freezed,Object? max = freezed,Object? step = freezed,Object? options = freezed,Object? applied = freezed,Object? appliedAt = freezed,Object? requested = freezed,Object? status = freezed,Object? rejectReason = freezed,Object? writable = null,}) {
  return _then(_BoilerConfigField(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String?,tier: freezed == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as String?,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as double?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as double?,step: freezed == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as double?,options: freezed == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<Object?>?,applied: freezed == applied ? _self.applied : applied // ignore: cast_nullable_to_non_nullable
as double?,appliedAt: freezed == appliedAt ? _self.appliedAt : appliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,requested: freezed == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as double?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,rejectReason: freezed == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String?,writable: null == writable ? _self.writable : writable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$BoilerWeather {

 String? get forecastState; double? get forecastWeight; double? get forecastBiasC; double? get forecastAppliedBiasC; double? get forecastSpreadC; double? get forecastSamples; double? get forecastOutdoorC;/// Read by Core from an entity current firmware does not publish; the
/// outdoor temperature comes from the `boiler.temp_outdoor` entity.
 double? get measuredOutdoorC; double? get predictedOutdoorC; double? get hypotheticalSupplyTargetC; double? get rawSupplyTargetC; String? get decisionReason; Object? get sentToDevice;
/// Create a copy of BoilerWeather
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoilerWeatherCopyWith<BoilerWeather> get copyWith => _$BoilerWeatherCopyWithImpl<BoilerWeather>(this as BoilerWeather, _$identity);

  /// Serializes this BoilerWeather to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BoilerWeather;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BoilerWeather&&(identical(other.forecastState, _this.forecastState) || other.forecastState == _this.forecastState)&&(identical(other.forecastWeight, _this.forecastWeight) || other.forecastWeight == _this.forecastWeight)&&(identical(other.forecastBiasC, _this.forecastBiasC) || other.forecastBiasC == _this.forecastBiasC)&&(identical(other.forecastAppliedBiasC, _this.forecastAppliedBiasC) || other.forecastAppliedBiasC == _this.forecastAppliedBiasC)&&(identical(other.forecastSpreadC, _this.forecastSpreadC) || other.forecastSpreadC == _this.forecastSpreadC)&&(identical(other.forecastSamples, _this.forecastSamples) || other.forecastSamples == _this.forecastSamples)&&(identical(other.forecastOutdoorC, _this.forecastOutdoorC) || other.forecastOutdoorC == _this.forecastOutdoorC)&&(identical(other.measuredOutdoorC, _this.measuredOutdoorC) || other.measuredOutdoorC == _this.measuredOutdoorC)&&(identical(other.predictedOutdoorC, _this.predictedOutdoorC) || other.predictedOutdoorC == _this.predictedOutdoorC)&&(identical(other.hypotheticalSupplyTargetC, _this.hypotheticalSupplyTargetC) || other.hypotheticalSupplyTargetC == _this.hypotheticalSupplyTargetC)&&(identical(other.rawSupplyTargetC, _this.rawSupplyTargetC) || other.rawSupplyTargetC == _this.rawSupplyTargetC)&&(identical(other.decisionReason, _this.decisionReason) || other.decisionReason == _this.decisionReason)&&const DeepCollectionEquality().equals(other.sentToDevice, _this.sentToDevice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BoilerWeather;
  return Object.hash(runtimeType,_this.forecastState,_this.forecastWeight,_this.forecastBiasC,_this.forecastAppliedBiasC,_this.forecastSpreadC,_this.forecastSamples,_this.forecastOutdoorC,_this.measuredOutdoorC,_this.predictedOutdoorC,_this.hypotheticalSupplyTargetC,_this.rawSupplyTargetC,_this.decisionReason,const DeepCollectionEquality().hash(_this.sentToDevice));
}

@override
String toString() {
  final _this = this as BoilerWeather;
  return 'BoilerWeather(forecastState: ${_this.forecastState}, forecastWeight: ${_this.forecastWeight}, forecastBiasC: ${_this.forecastBiasC}, forecastAppliedBiasC: ${_this.forecastAppliedBiasC}, forecastSpreadC: ${_this.forecastSpreadC}, forecastSamples: ${_this.forecastSamples}, forecastOutdoorC: ${_this.forecastOutdoorC}, measuredOutdoorC: ${_this.measuredOutdoorC}, predictedOutdoorC: ${_this.predictedOutdoorC}, hypotheticalSupplyTargetC: ${_this.hypotheticalSupplyTargetC}, rawSupplyTargetC: ${_this.rawSupplyTargetC}, decisionReason: ${_this.decisionReason}, sentToDevice: ${_this.sentToDevice})';
}


}

/// @nodoc
abstract mixin class $BoilerWeatherCopyWith<$Res>  {
  factory $BoilerWeatherCopyWith(BoilerWeather value, $Res Function(BoilerWeather) _then) = _$BoilerWeatherCopyWithImpl;
@useResult
$Res call({
 String? forecastState, double? forecastWeight, double? forecastBiasC, double? forecastAppliedBiasC, double? forecastSpreadC, double? forecastSamples, double? forecastOutdoorC, double? measuredOutdoorC, double? predictedOutdoorC, double? hypotheticalSupplyTargetC, double? rawSupplyTargetC, String? decisionReason, Object? sentToDevice
});




}
/// @nodoc
class _$BoilerWeatherCopyWithImpl<$Res>
    implements $BoilerWeatherCopyWith<$Res> {
  _$BoilerWeatherCopyWithImpl(this._self, this._then);

  final BoilerWeather _self;
  final $Res Function(BoilerWeather) _then;

/// Create a copy of BoilerWeather
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? forecastState = freezed,Object? forecastWeight = freezed,Object? forecastBiasC = freezed,Object? forecastAppliedBiasC = freezed,Object? forecastSpreadC = freezed,Object? forecastSamples = freezed,Object? forecastOutdoorC = freezed,Object? measuredOutdoorC = freezed,Object? predictedOutdoorC = freezed,Object? hypotheticalSupplyTargetC = freezed,Object? rawSupplyTargetC = freezed,Object? decisionReason = freezed,Object? sentToDevice = freezed,}) {
  return _then(BoilerWeather(
forecastState: freezed == forecastState ? _self.forecastState : forecastState // ignore: cast_nullable_to_non_nullable
as String?,forecastWeight: freezed == forecastWeight ? _self.forecastWeight : forecastWeight // ignore: cast_nullable_to_non_nullable
as double?,forecastBiasC: freezed == forecastBiasC ? _self.forecastBiasC : forecastBiasC // ignore: cast_nullable_to_non_nullable
as double?,forecastAppliedBiasC: freezed == forecastAppliedBiasC ? _self.forecastAppliedBiasC : forecastAppliedBiasC // ignore: cast_nullable_to_non_nullable
as double?,forecastSpreadC: freezed == forecastSpreadC ? _self.forecastSpreadC : forecastSpreadC // ignore: cast_nullable_to_non_nullable
as double?,forecastSamples: freezed == forecastSamples ? _self.forecastSamples : forecastSamples // ignore: cast_nullable_to_non_nullable
as double?,forecastOutdoorC: freezed == forecastOutdoorC ? _self.forecastOutdoorC : forecastOutdoorC // ignore: cast_nullable_to_non_nullable
as double?,measuredOutdoorC: freezed == measuredOutdoorC ? _self.measuredOutdoorC : measuredOutdoorC // ignore: cast_nullable_to_non_nullable
as double?,predictedOutdoorC: freezed == predictedOutdoorC ? _self.predictedOutdoorC : predictedOutdoorC // ignore: cast_nullable_to_non_nullable
as double?,hypotheticalSupplyTargetC: freezed == hypotheticalSupplyTargetC ? _self.hypotheticalSupplyTargetC : hypotheticalSupplyTargetC // ignore: cast_nullable_to_non_nullable
as double?,rawSupplyTargetC: freezed == rawSupplyTargetC ? _self.rawSupplyTargetC : rawSupplyTargetC // ignore: cast_nullable_to_non_nullable
as double?,decisionReason: freezed == decisionReason ? _self.decisionReason : decisionReason // ignore: cast_nullable_to_non_nullable
as String?,sentToDevice: freezed == sentToDevice ? _self.sentToDevice : sentToDevice ,
  ));
}

}


/// Adds pattern-matching-related methods to [BoilerWeather].
extension BoilerWeatherPatterns on BoilerWeather {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BoilerWeather value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BoilerWeather() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BoilerWeather value)  $default,){
final _that = this;
switch (_that) {
case _BoilerWeather():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BoilerWeather value)?  $default,){
final _that = this;
switch (_that) {
case _BoilerWeather() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? forecastState,  double? forecastWeight,  double? forecastBiasC,  double? forecastAppliedBiasC,  double? forecastSpreadC,  double? forecastSamples,  double? forecastOutdoorC,  double? measuredOutdoorC,  double? predictedOutdoorC,  double? hypotheticalSupplyTargetC,  double? rawSupplyTargetC,  String? decisionReason,  Object? sentToDevice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BoilerWeather() when $default != null:
return $default(_that.forecastState,_that.forecastWeight,_that.forecastBiasC,_that.forecastAppliedBiasC,_that.forecastSpreadC,_that.forecastSamples,_that.forecastOutdoorC,_that.measuredOutdoorC,_that.predictedOutdoorC,_that.hypotheticalSupplyTargetC,_that.rawSupplyTargetC,_that.decisionReason,_that.sentToDevice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? forecastState,  double? forecastWeight,  double? forecastBiasC,  double? forecastAppliedBiasC,  double? forecastSpreadC,  double? forecastSamples,  double? forecastOutdoorC,  double? measuredOutdoorC,  double? predictedOutdoorC,  double? hypotheticalSupplyTargetC,  double? rawSupplyTargetC,  String? decisionReason,  Object? sentToDevice)  $default,) {final _that = this;
switch (_that) {
case _BoilerWeather():
return $default(_that.forecastState,_that.forecastWeight,_that.forecastBiasC,_that.forecastAppliedBiasC,_that.forecastSpreadC,_that.forecastSamples,_that.forecastOutdoorC,_that.measuredOutdoorC,_that.predictedOutdoorC,_that.hypotheticalSupplyTargetC,_that.rawSupplyTargetC,_that.decisionReason,_that.sentToDevice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? forecastState,  double? forecastWeight,  double? forecastBiasC,  double? forecastAppliedBiasC,  double? forecastSpreadC,  double? forecastSamples,  double? forecastOutdoorC,  double? measuredOutdoorC,  double? predictedOutdoorC,  double? hypotheticalSupplyTargetC,  double? rawSupplyTargetC,  String? decisionReason,  Object? sentToDevice)?  $default,) {final _that = this;
switch (_that) {
case _BoilerWeather() when $default != null:
return $default(_that.forecastState,_that.forecastWeight,_that.forecastBiasC,_that.forecastAppliedBiasC,_that.forecastSpreadC,_that.forecastSamples,_that.forecastOutdoorC,_that.measuredOutdoorC,_that.predictedOutdoorC,_that.hypotheticalSupplyTargetC,_that.rawSupplyTargetC,_that.decisionReason,_that.sentToDevice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BoilerWeather implements BoilerWeather {
  const _BoilerWeather({this.forecastState, this.forecastWeight, this.forecastBiasC, this.forecastAppliedBiasC, this.forecastSpreadC, this.forecastSamples, this.forecastOutdoorC, this.measuredOutdoorC, this.predictedOutdoorC, this.hypotheticalSupplyTargetC, this.rawSupplyTargetC, this.decisionReason, this.sentToDevice});
  factory _BoilerWeather.fromJson(Map<String, dynamic> json) => _$BoilerWeatherFromJson(json);

@override final  String? forecastState;
@override final  double? forecastWeight;
@override final  double? forecastBiasC;
@override final  double? forecastAppliedBiasC;
@override final  double? forecastSpreadC;
@override final  double? forecastSamples;
@override final  double? forecastOutdoorC;
/// Read by Core from an entity current firmware does not publish; the
/// outdoor temperature comes from the `boiler.temp_outdoor` entity.
@override final  double? measuredOutdoorC;
@override final  double? predictedOutdoorC;
@override final  double? hypotheticalSupplyTargetC;
@override final  double? rawSupplyTargetC;
@override final  String? decisionReason;
@override final  Object? sentToDevice;

/// Create a copy of BoilerWeather
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoilerWeatherCopyWith<_BoilerWeather> get copyWith => __$BoilerWeatherCopyWithImpl<_BoilerWeather>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BoilerWeatherToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BoilerWeather&&(identical(other.forecastState, forecastState) || other.forecastState == forecastState)&&(identical(other.forecastWeight, forecastWeight) || other.forecastWeight == forecastWeight)&&(identical(other.forecastBiasC, forecastBiasC) || other.forecastBiasC == forecastBiasC)&&(identical(other.forecastAppliedBiasC, forecastAppliedBiasC) || other.forecastAppliedBiasC == forecastAppliedBiasC)&&(identical(other.forecastSpreadC, forecastSpreadC) || other.forecastSpreadC == forecastSpreadC)&&(identical(other.forecastSamples, forecastSamples) || other.forecastSamples == forecastSamples)&&(identical(other.forecastOutdoorC, forecastOutdoorC) || other.forecastOutdoorC == forecastOutdoorC)&&(identical(other.measuredOutdoorC, measuredOutdoorC) || other.measuredOutdoorC == measuredOutdoorC)&&(identical(other.predictedOutdoorC, predictedOutdoorC) || other.predictedOutdoorC == predictedOutdoorC)&&(identical(other.hypotheticalSupplyTargetC, hypotheticalSupplyTargetC) || other.hypotheticalSupplyTargetC == hypotheticalSupplyTargetC)&&(identical(other.rawSupplyTargetC, rawSupplyTargetC) || other.rawSupplyTargetC == rawSupplyTargetC)&&(identical(other.decisionReason, decisionReason) || other.decisionReason == decisionReason)&&const DeepCollectionEquality().equals(other.sentToDevice, sentToDevice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,forecastState,forecastWeight,forecastBiasC,forecastAppliedBiasC,forecastSpreadC,forecastSamples,forecastOutdoorC,measuredOutdoorC,predictedOutdoorC,hypotheticalSupplyTargetC,rawSupplyTargetC,decisionReason,const DeepCollectionEquality().hash(sentToDevice));
}

@override
String toString() {
    return 'BoilerWeather(forecastState: $forecastState, forecastWeight: $forecastWeight, forecastBiasC: $forecastBiasC, forecastAppliedBiasC: $forecastAppliedBiasC, forecastSpreadC: $forecastSpreadC, forecastSamples: $forecastSamples, forecastOutdoorC: $forecastOutdoorC, measuredOutdoorC: $measuredOutdoorC, predictedOutdoorC: $predictedOutdoorC, hypotheticalSupplyTargetC: $hypotheticalSupplyTargetC, rawSupplyTargetC: $rawSupplyTargetC, decisionReason: $decisionReason, sentToDevice: $sentToDevice)';
}


}

/// @nodoc
abstract mixin class _$BoilerWeatherCopyWith<$Res> implements $BoilerWeatherCopyWith<$Res> {
  factory _$BoilerWeatherCopyWith(_BoilerWeather value, $Res Function(_BoilerWeather) _then) = __$BoilerWeatherCopyWithImpl;
@override @useResult
$Res call({
 String? forecastState, double? forecastWeight, double? forecastBiasC, double? forecastAppliedBiasC, double? forecastSpreadC, double? forecastSamples, double? forecastOutdoorC, double? measuredOutdoorC, double? predictedOutdoorC, double? hypotheticalSupplyTargetC, double? rawSupplyTargetC, String? decisionReason, Object? sentToDevice
});




}
/// @nodoc
class __$BoilerWeatherCopyWithImpl<$Res>
    implements _$BoilerWeatherCopyWith<$Res> {
  __$BoilerWeatherCopyWithImpl(this._self, this._then);

  final _BoilerWeather _self;
  final $Res Function(_BoilerWeather) _then;

/// Create a copy of BoilerWeather
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? forecastState = freezed,Object? forecastWeight = freezed,Object? forecastBiasC = freezed,Object? forecastAppliedBiasC = freezed,Object? forecastSpreadC = freezed,Object? forecastSamples = freezed,Object? forecastOutdoorC = freezed,Object? measuredOutdoorC = freezed,Object? predictedOutdoorC = freezed,Object? hypotheticalSupplyTargetC = freezed,Object? rawSupplyTargetC = freezed,Object? decisionReason = freezed,Object? sentToDevice = freezed,}) {
  return _then(_BoilerWeather(
forecastState: freezed == forecastState ? _self.forecastState : forecastState // ignore: cast_nullable_to_non_nullable
as String?,forecastWeight: freezed == forecastWeight ? _self.forecastWeight : forecastWeight // ignore: cast_nullable_to_non_nullable
as double?,forecastBiasC: freezed == forecastBiasC ? _self.forecastBiasC : forecastBiasC // ignore: cast_nullable_to_non_nullable
as double?,forecastAppliedBiasC: freezed == forecastAppliedBiasC ? _self.forecastAppliedBiasC : forecastAppliedBiasC // ignore: cast_nullable_to_non_nullable
as double?,forecastSpreadC: freezed == forecastSpreadC ? _self.forecastSpreadC : forecastSpreadC // ignore: cast_nullable_to_non_nullable
as double?,forecastSamples: freezed == forecastSamples ? _self.forecastSamples : forecastSamples // ignore: cast_nullable_to_non_nullable
as double?,forecastOutdoorC: freezed == forecastOutdoorC ? _self.forecastOutdoorC : forecastOutdoorC // ignore: cast_nullable_to_non_nullable
as double?,measuredOutdoorC: freezed == measuredOutdoorC ? _self.measuredOutdoorC : measuredOutdoorC // ignore: cast_nullable_to_non_nullable
as double?,predictedOutdoorC: freezed == predictedOutdoorC ? _self.predictedOutdoorC : predictedOutdoorC // ignore: cast_nullable_to_non_nullable
as double?,hypotheticalSupplyTargetC: freezed == hypotheticalSupplyTargetC ? _self.hypotheticalSupplyTargetC : hypotheticalSupplyTargetC // ignore: cast_nullable_to_non_nullable
as double?,rawSupplyTargetC: freezed == rawSupplyTargetC ? _self.rawSupplyTargetC : rawSupplyTargetC // ignore: cast_nullable_to_non_nullable
as double?,decisionReason: freezed == decisionReason ? _self.decisionReason : decisionReason // ignore: cast_nullable_to_non_nullable
as String?,sentToDevice: freezed == sentToDevice ? _self.sentToDevice : sentToDevice ,
  ));
}


}


/// @nodoc
mixin _$BoilerStrategy {

 String? get active; String? get requested; List<Object?> get available;
/// Create a copy of BoilerStrategy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoilerStrategyCopyWith<BoilerStrategy> get copyWith => _$BoilerStrategyCopyWithImpl<BoilerStrategy>(this as BoilerStrategy, _$identity);

  /// Serializes this BoilerStrategy to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BoilerStrategy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BoilerStrategy&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.requested, _this.requested) || other.requested == _this.requested)&&const DeepCollectionEquality().equals(other.available, _this.available));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BoilerStrategy;
  return Object.hash(runtimeType,_this.active,_this.requested,const DeepCollectionEquality().hash(_this.available));
}

@override
String toString() {
  final _this = this as BoilerStrategy;
  return 'BoilerStrategy(active: ${_this.active}, requested: ${_this.requested}, available: ${_this.available})';
}


}

/// @nodoc
abstract mixin class $BoilerStrategyCopyWith<$Res>  {
  factory $BoilerStrategyCopyWith(BoilerStrategy value, $Res Function(BoilerStrategy) _then) = _$BoilerStrategyCopyWithImpl;
@useResult
$Res call({
 String? active, String? requested, List<Object?> available
});




}
/// @nodoc
class _$BoilerStrategyCopyWithImpl<$Res>
    implements $BoilerStrategyCopyWith<$Res> {
  _$BoilerStrategyCopyWithImpl(this._self, this._then);

  final BoilerStrategy _self;
  final $Res Function(BoilerStrategy) _then;

/// Create a copy of BoilerStrategy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? active = freezed,Object? requested = freezed,Object? available = null,}) {
  return _then(BoilerStrategy(
active: freezed == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as String?,requested: freezed == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as String?,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as List<Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [BoilerStrategy].
extension BoilerStrategyPatterns on BoilerStrategy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BoilerStrategy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BoilerStrategy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BoilerStrategy value)  $default,){
final _that = this;
switch (_that) {
case _BoilerStrategy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BoilerStrategy value)?  $default,){
final _that = this;
switch (_that) {
case _BoilerStrategy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? active,  String? requested,  List<Object?> available)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BoilerStrategy() when $default != null:
return $default(_that.active,_that.requested,_that.available);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? active,  String? requested,  List<Object?> available)  $default,) {final _that = this;
switch (_that) {
case _BoilerStrategy():
return $default(_that.active,_that.requested,_that.available);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? active,  String? requested,  List<Object?> available)?  $default,) {final _that = this;
switch (_that) {
case _BoilerStrategy() when $default != null:
return $default(_that.active,_that.requested,_that.available);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BoilerStrategy implements BoilerStrategy {
  const _BoilerStrategy({this.active, this.requested,  List<Object?> available = const <Object?>[]}): _available = available;
  factory _BoilerStrategy.fromJson(Map<String, dynamic> json) => _$BoilerStrategyFromJson(json);

@override final  String? active;
@override final  String? requested;
 final  List<Object?> _available;
@override@JsonKey() List<Object?> get available {
  if (_available is EqualUnmodifiableListView) return _available;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_available);
}


/// Create a copy of BoilerStrategy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoilerStrategyCopyWith<_BoilerStrategy> get copyWith => __$BoilerStrategyCopyWithImpl<_BoilerStrategy>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BoilerStrategyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BoilerStrategy&&(identical(other.active, active) || other.active == active)&&(identical(other.requested, requested) || other.requested == requested)&&const DeepCollectionEquality().equals(other.available, _available));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,active,requested,const DeepCollectionEquality().hash(_available));
}

@override
String toString() {
    return 'BoilerStrategy(active: $active, requested: $requested, available: $available)';
}


}

/// @nodoc
abstract mixin class _$BoilerStrategyCopyWith<$Res> implements $BoilerStrategyCopyWith<$Res> {
  factory _$BoilerStrategyCopyWith(_BoilerStrategy value, $Res Function(_BoilerStrategy) _then) = __$BoilerStrategyCopyWithImpl;
@override @useResult
$Res call({
 String? active, String? requested, List<Object?> available
});




}
/// @nodoc
class __$BoilerStrategyCopyWithImpl<$Res>
    implements _$BoilerStrategyCopyWith<$Res> {
  __$BoilerStrategyCopyWithImpl(this._self, this._then);

  final _BoilerStrategy _self;
  final $Res Function(_BoilerStrategy) _then;

/// Create a copy of BoilerStrategy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? active = freezed,Object? requested = freezed,Object? available = null,}) {
  return _then(_BoilerStrategy(
active: freezed == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as String?,requested: freezed == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as String?,available: null == available ? _self._available : available // ignore: cast_nullable_to_non_nullable
as List<Object?>,
  ));
}


}

// dart format on
