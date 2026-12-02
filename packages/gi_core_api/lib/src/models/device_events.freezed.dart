// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_events.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeviceEvent {

 String get id;/// Position in the device's own journal; a decimal number as text.
 String get sourceEventId; String get deviceTimestampMs; String get severity; String get module; String get code; DateTime get receivedAt; String? get payloadHex;
/// Create a copy of DeviceEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceEventCopyWith<DeviceEvent> get copyWith => _$DeviceEventCopyWithImpl<DeviceEvent>(this as DeviceEvent, _$identity);

  /// Serializes this DeviceEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeviceEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sourceEventId, _this.sourceEventId) || other.sourceEventId == _this.sourceEventId)&&(identical(other.deviceTimestampMs, _this.deviceTimestampMs) || other.deviceTimestampMs == _this.deviceTimestampMs)&&(identical(other.severity, _this.severity) || other.severity == _this.severity)&&(identical(other.module, _this.module) || other.module == _this.module)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.receivedAt, _this.receivedAt) || other.receivedAt == _this.receivedAt)&&(identical(other.payloadHex, _this.payloadHex) || other.payloadHex == _this.payloadHex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeviceEvent;
  return Object.hash(runtimeType,_this.id,_this.sourceEventId,_this.deviceTimestampMs,_this.severity,_this.module,_this.code,_this.receivedAt,_this.payloadHex);
}

@override
String toString() {
  final _this = this as DeviceEvent;
  return 'DeviceEvent(id: ${_this.id}, sourceEventId: ${_this.sourceEventId}, deviceTimestampMs: ${_this.deviceTimestampMs}, severity: ${_this.severity}, module: ${_this.module}, code: ${_this.code}, receivedAt: ${_this.receivedAt}, payloadHex: ${_this.payloadHex})';
}


}

/// @nodoc
abstract mixin class $DeviceEventCopyWith<$Res>  {
  factory $DeviceEventCopyWith(DeviceEvent value, $Res Function(DeviceEvent) _then) = _$DeviceEventCopyWithImpl;
@useResult
$Res call({
 String id, String sourceEventId, String deviceTimestampMs, String severity, String module, String code, DateTime receivedAt, String? payloadHex
});




}
/// @nodoc
class _$DeviceEventCopyWithImpl<$Res>
    implements $DeviceEventCopyWith<$Res> {
  _$DeviceEventCopyWithImpl(this._self, this._then);

  final DeviceEvent _self;
  final $Res Function(DeviceEvent) _then;

/// Create a copy of DeviceEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sourceEventId = null,Object? deviceTimestampMs = null,Object? severity = null,Object? module = null,Object? code = null,Object? receivedAt = null,Object? payloadHex = freezed,}) {
  return _then(DeviceEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sourceEventId: null == sourceEventId ? _self.sourceEventId : sourceEventId // ignore: cast_nullable_to_non_nullable
as String,deviceTimestampMs: null == deviceTimestampMs ? _self.deviceTimestampMs : deviceTimestampMs // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,module: null == module ? _self.module : module // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,receivedAt: null == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,payloadHex: freezed == payloadHex ? _self.payloadHex : payloadHex // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceEvent].
extension DeviceEventPatterns on DeviceEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceEvent value)  $default,){
final _that = this;
switch (_that) {
case _DeviceEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceEvent value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sourceEventId,  String deviceTimestampMs,  String severity,  String module,  String code,  DateTime receivedAt,  String? payloadHex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceEvent() when $default != null:
return $default(_that.id,_that.sourceEventId,_that.deviceTimestampMs,_that.severity,_that.module,_that.code,_that.receivedAt,_that.payloadHex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sourceEventId,  String deviceTimestampMs,  String severity,  String module,  String code,  DateTime receivedAt,  String? payloadHex)  $default,) {final _that = this;
switch (_that) {
case _DeviceEvent():
return $default(_that.id,_that.sourceEventId,_that.deviceTimestampMs,_that.severity,_that.module,_that.code,_that.receivedAt,_that.payloadHex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sourceEventId,  String deviceTimestampMs,  String severity,  String module,  String code,  DateTime receivedAt,  String? payloadHex)?  $default,) {final _that = this;
switch (_that) {
case _DeviceEvent() when $default != null:
return $default(_that.id,_that.sourceEventId,_that.deviceTimestampMs,_that.severity,_that.module,_that.code,_that.receivedAt,_that.payloadHex);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceEvent implements DeviceEvent {
  const _DeviceEvent({required this.id, required this.sourceEventId, required this.deviceTimestampMs, required this.severity, required this.module, required this.code, required this.receivedAt, this.payloadHex});
  factory _DeviceEvent.fromJson(Map<String, dynamic> json) => _$DeviceEventFromJson(json);

@override final  String id;
/// Position in the device's own journal; a decimal number as text.
@override final  String sourceEventId;
@override final  String deviceTimestampMs;
@override final  String severity;
@override final  String module;
@override final  String code;
@override final  DateTime receivedAt;
@override final  String? payloadHex;

/// Create a copy of DeviceEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceEventCopyWith<_DeviceEvent> get copyWith => __$DeviceEventCopyWithImpl<_DeviceEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.sourceEventId, sourceEventId) || other.sourceEventId == sourceEventId)&&(identical(other.deviceTimestampMs, deviceTimestampMs) || other.deviceTimestampMs == deviceTimestampMs)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.module, module) || other.module == module)&&(identical(other.code, code) || other.code == code)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&(identical(other.payloadHex, payloadHex) || other.payloadHex == payloadHex));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,sourceEventId,deviceTimestampMs,severity,module,code,receivedAt,payloadHex);
}

@override
String toString() {
    return 'DeviceEvent(id: $id, sourceEventId: $sourceEventId, deviceTimestampMs: $deviceTimestampMs, severity: $severity, module: $module, code: $code, receivedAt: $receivedAt, payloadHex: $payloadHex)';
}


}

/// @nodoc
abstract mixin class _$DeviceEventCopyWith<$Res> implements $DeviceEventCopyWith<$Res> {
  factory _$DeviceEventCopyWith(_DeviceEvent value, $Res Function(_DeviceEvent) _then) = __$DeviceEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String sourceEventId, String deviceTimestampMs, String severity, String module, String code, DateTime receivedAt, String? payloadHex
});




}
/// @nodoc
class __$DeviceEventCopyWithImpl<$Res>
    implements _$DeviceEventCopyWith<$Res> {
  __$DeviceEventCopyWithImpl(this._self, this._then);

  final _DeviceEvent _self;
  final $Res Function(_DeviceEvent) _then;

/// Create a copy of DeviceEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sourceEventId = null,Object? deviceTimestampMs = null,Object? severity = null,Object? module = null,Object? code = null,Object? receivedAt = null,Object? payloadHex = freezed,}) {
  return _then(_DeviceEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sourceEventId: null == sourceEventId ? _self.sourceEventId : sourceEventId // ignore: cast_nullable_to_non_nullable
as String,deviceTimestampMs: null == deviceTimestampMs ? _self.deviceTimestampMs : deviceTimestampMs // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,module: null == module ? _self.module : module // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,receivedAt: null == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,payloadHex: freezed == payloadHex ? _self.payloadHex : payloadHex // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DeviceEvents {

 String get deviceId; List<DeviceEvent> get events;
/// Create a copy of DeviceEvents
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceEventsCopyWith<DeviceEvents> get copyWith => _$DeviceEventsCopyWithImpl<DeviceEvents>(this as DeviceEvents, _$identity);

  /// Serializes this DeviceEvents to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeviceEvents;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceEvents&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&const DeepCollectionEquality().equals(other.events, _this.events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeviceEvents;
  return Object.hash(runtimeType,_this.deviceId,const DeepCollectionEquality().hash(_this.events));
}

@override
String toString() {
  final _this = this as DeviceEvents;
  return 'DeviceEvents(deviceId: ${_this.deviceId}, events: ${_this.events})';
}


}

/// @nodoc
abstract mixin class $DeviceEventsCopyWith<$Res>  {
  factory $DeviceEventsCopyWith(DeviceEvents value, $Res Function(DeviceEvents) _then) = _$DeviceEventsCopyWithImpl;
@useResult
$Res call({
 String deviceId, List<DeviceEvent> events
});




}
/// @nodoc
class _$DeviceEventsCopyWithImpl<$Res>
    implements $DeviceEventsCopyWith<$Res> {
  _$DeviceEventsCopyWithImpl(this._self, this._then);

  final DeviceEvents _self;
  final $Res Function(DeviceEvents) _then;

/// Create a copy of DeviceEvents
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceId = null,Object? events = null,}) {
  return _then(DeviceEvents(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<DeviceEvent>,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceEvents].
extension DeviceEventsPatterns on DeviceEvents {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceEvents value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceEvents() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceEvents value)  $default,){
final _that = this;
switch (_that) {
case _DeviceEvents():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceEvents value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceEvents() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String deviceId,  List<DeviceEvent> events)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceEvents() when $default != null:
return $default(_that.deviceId,_that.events);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String deviceId,  List<DeviceEvent> events)  $default,) {final _that = this;
switch (_that) {
case _DeviceEvents():
return $default(_that.deviceId,_that.events);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String deviceId,  List<DeviceEvent> events)?  $default,) {final _that = this;
switch (_that) {
case _DeviceEvents() when $default != null:
return $default(_that.deviceId,_that.events);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceEvents implements DeviceEvents {
  const _DeviceEvents({required this.deviceId,  List<DeviceEvent> events = const <DeviceEvent>[]}): _events = events;
  factory _DeviceEvents.fromJson(Map<String, dynamic> json) => _$DeviceEventsFromJson(json);

@override final  String deviceId;
 final  List<DeviceEvent> _events;
@override@JsonKey() List<DeviceEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}


/// Create a copy of DeviceEvents
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceEventsCopyWith<_DeviceEvents> get copyWith => __$DeviceEventsCopyWithImpl<_DeviceEvents>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceEventsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceEvents&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&const DeepCollectionEquality().equals(other.events, _events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,deviceId,const DeepCollectionEquality().hash(_events));
}

@override
String toString() {
    return 'DeviceEvents(deviceId: $deviceId, events: $events)';
}


}

/// @nodoc
abstract mixin class _$DeviceEventsCopyWith<$Res> implements $DeviceEventsCopyWith<$Res> {
  factory _$DeviceEventsCopyWith(_DeviceEvents value, $Res Function(_DeviceEvents) _then) = __$DeviceEventsCopyWithImpl;
@override @useResult
$Res call({
 String deviceId, List<DeviceEvent> events
});




}
/// @nodoc
class __$DeviceEventsCopyWithImpl<$Res>
    implements _$DeviceEventsCopyWith<$Res> {
  __$DeviceEventsCopyWithImpl(this._self, this._then);

  final _DeviceEvents _self;
  final $Res Function(_DeviceEvents) _then;

/// Create a copy of DeviceEvents
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceId = null,Object? events = null,}) {
  return _then(_DeviceEvents(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<DeviceEvent>,
  ));
}


}

// dart format on
