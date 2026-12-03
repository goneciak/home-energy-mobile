// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_pairing.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DevicePairing {

 String get pairingId; String get homeId; String get name;@JsonKey(unknownEnumValue: PairingState.unknown) PairingState get state;/// Set only once [state] is [PairingState.completed].
 String? get deviceId;/// `EXPIRED`, `SESSION_GONE`, `DEVICE_REFUSED`, `CANCELLED_BY_OWNER`.
 String? get failureCode; String get deviceType; String get deviceLabel;
/// Create a copy of DevicePairing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevicePairingCopyWith<DevicePairing> get copyWith => _$DevicePairingCopyWithImpl<DevicePairing>(this as DevicePairing, _$identity);

  /// Serializes this DevicePairing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DevicePairing;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevicePairing&&(identical(other.pairingId, _this.pairingId) || other.pairingId == _this.pairingId)&&(identical(other.homeId, _this.homeId) || other.homeId == _this.homeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.failureCode, _this.failureCode) || other.failureCode == _this.failureCode)&&(identical(other.deviceType, _this.deviceType) || other.deviceType == _this.deviceType)&&(identical(other.deviceLabel, _this.deviceLabel) || other.deviceLabel == _this.deviceLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DevicePairing;
  return Object.hash(runtimeType,_this.pairingId,_this.homeId,_this.name,_this.state,_this.deviceId,_this.failureCode,_this.deviceType,_this.deviceLabel);
}

@override
String toString() {
  final _this = this as DevicePairing;
  return 'DevicePairing(pairingId: ${_this.pairingId}, homeId: ${_this.homeId}, name: ${_this.name}, state: ${_this.state}, deviceId: ${_this.deviceId}, failureCode: ${_this.failureCode}, deviceType: ${_this.deviceType}, deviceLabel: ${_this.deviceLabel})';
}


}

/// @nodoc
abstract mixin class $DevicePairingCopyWith<$Res>  {
  factory $DevicePairingCopyWith(DevicePairing value, $Res Function(DevicePairing) _then) = _$DevicePairingCopyWithImpl;
@useResult
$Res call({
 String pairingId, String homeId, String name,@JsonKey(unknownEnumValue: PairingState.unknown) PairingState state, String? deviceId, String? failureCode, String deviceType, String deviceLabel
});




}
/// @nodoc
class _$DevicePairingCopyWithImpl<$Res>
    implements $DevicePairingCopyWith<$Res> {
  _$DevicePairingCopyWithImpl(this._self, this._then);

  final DevicePairing _self;
  final $Res Function(DevicePairing) _then;

/// Create a copy of DevicePairing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pairingId = null,Object? homeId = null,Object? name = null,Object? state = null,Object? deviceId = freezed,Object? failureCode = freezed,Object? deviceType = null,Object? deviceLabel = null,}) {
  return _then(DevicePairing(
pairingId: null == pairingId ? _self.pairingId : pairingId // ignore: cast_nullable_to_non_nullable
as String,homeId: null == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as PairingState,deviceId: freezed == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,deviceType: null == deviceType ? _self.deviceType : deviceType // ignore: cast_nullable_to_non_nullable
as String,deviceLabel: null == deviceLabel ? _self.deviceLabel : deviceLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DevicePairing].
extension DevicePairingPatterns on DevicePairing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DevicePairing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DevicePairing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DevicePairing value)  $default,){
final _that = this;
switch (_that) {
case _DevicePairing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DevicePairing value)?  $default,){
final _that = this;
switch (_that) {
case _DevicePairing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String pairingId,  String homeId,  String name, @JsonKey(unknownEnumValue: PairingState.unknown)  PairingState state,  String? deviceId,  String? failureCode,  String deviceType,  String deviceLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DevicePairing() when $default != null:
return $default(_that.pairingId,_that.homeId,_that.name,_that.state,_that.deviceId,_that.failureCode,_that.deviceType,_that.deviceLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String pairingId,  String homeId,  String name, @JsonKey(unknownEnumValue: PairingState.unknown)  PairingState state,  String? deviceId,  String? failureCode,  String deviceType,  String deviceLabel)  $default,) {final _that = this;
switch (_that) {
case _DevicePairing():
return $default(_that.pairingId,_that.homeId,_that.name,_that.state,_that.deviceId,_that.failureCode,_that.deviceType,_that.deviceLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String pairingId,  String homeId,  String name, @JsonKey(unknownEnumValue: PairingState.unknown)  PairingState state,  String? deviceId,  String? failureCode,  String deviceType,  String deviceLabel)?  $default,) {final _that = this;
switch (_that) {
case _DevicePairing() when $default != null:
return $default(_that.pairingId,_that.homeId,_that.name,_that.state,_that.deviceId,_that.failureCode,_that.deviceType,_that.deviceLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DevicePairing implements DevicePairing {
  const _DevicePairing({required this.pairingId, required this.homeId, required this.name, @JsonKey(unknownEnumValue: PairingState.unknown) this.state = PairingState.unknown, this.deviceId, this.failureCode, this.deviceType = '', this.deviceLabel = ''});
  factory _DevicePairing.fromJson(Map<String, dynamic> json) => _$DevicePairingFromJson(json);

@override final  String pairingId;
@override final  String homeId;
@override final  String name;
@override@JsonKey(unknownEnumValue: PairingState.unknown) final  PairingState state;
/// Set only once [state] is [PairingState.completed].
@override final  String? deviceId;
/// `EXPIRED`, `SESSION_GONE`, `DEVICE_REFUSED`, `CANCELLED_BY_OWNER`.
@override final  String? failureCode;
@override@JsonKey() final  String deviceType;
@override@JsonKey() final  String deviceLabel;

/// Create a copy of DevicePairing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DevicePairingCopyWith<_DevicePairing> get copyWith => __$DevicePairingCopyWithImpl<_DevicePairing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DevicePairingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DevicePairing&&(identical(other.pairingId, pairingId) || other.pairingId == pairingId)&&(identical(other.homeId, homeId) || other.homeId == homeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.state, state) || other.state == state)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.failureCode, failureCode) || other.failureCode == failureCode)&&(identical(other.deviceType, deviceType) || other.deviceType == deviceType)&&(identical(other.deviceLabel, deviceLabel) || other.deviceLabel == deviceLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pairingId,homeId,name,state,deviceId,failureCode,deviceType,deviceLabel);
}

@override
String toString() {
    return 'DevicePairing(pairingId: $pairingId, homeId: $homeId, name: $name, state: $state, deviceId: $deviceId, failureCode: $failureCode, deviceType: $deviceType, deviceLabel: $deviceLabel)';
}


}

/// @nodoc
abstract mixin class _$DevicePairingCopyWith<$Res> implements $DevicePairingCopyWith<$Res> {
  factory _$DevicePairingCopyWith(_DevicePairing value, $Res Function(_DevicePairing) _then) = __$DevicePairingCopyWithImpl;
@override @useResult
$Res call({
 String pairingId, String homeId, String name,@JsonKey(unknownEnumValue: PairingState.unknown) PairingState state, String? deviceId, String? failureCode, String deviceType, String deviceLabel
});




}
/// @nodoc
class __$DevicePairingCopyWithImpl<$Res>
    implements _$DevicePairingCopyWith<$Res> {
  __$DevicePairingCopyWithImpl(this._self, this._then);

  final _DevicePairing _self;
  final $Res Function(_DevicePairing) _then;

/// Create a copy of DevicePairing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pairingId = null,Object? homeId = null,Object? name = null,Object? state = null,Object? deviceId = freezed,Object? failureCode = freezed,Object? deviceType = null,Object? deviceLabel = null,}) {
  return _then(_DevicePairing(
pairingId: null == pairingId ? _self.pairingId : pairingId // ignore: cast_nullable_to_non_nullable
as String,homeId: null == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as PairingState,deviceId: freezed == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,failureCode: freezed == failureCode ? _self.failureCode : failureCode // ignore: cast_nullable_to_non_nullable
as String?,deviceType: null == deviceType ? _self.deviceType : deviceType // ignore: cast_nullable_to_non_nullable
as String,deviceLabel: null == deviceLabel ? _self.deviceLabel : deviceLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DeviceUnpairResult {

 String get deviceId; bool get unpaired;/// `false` when GI Cloud did not confirm revoking the device's identity.
 bool get cloudIdentityRevoked;
/// Create a copy of DeviceUnpairResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceUnpairResultCopyWith<DeviceUnpairResult> get copyWith => _$DeviceUnpairResultCopyWithImpl<DeviceUnpairResult>(this as DeviceUnpairResult, _$identity);

  /// Serializes this DeviceUnpairResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeviceUnpairResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceUnpairResult&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.unpaired, _this.unpaired) || other.unpaired == _this.unpaired)&&(identical(other.cloudIdentityRevoked, _this.cloudIdentityRevoked) || other.cloudIdentityRevoked == _this.cloudIdentityRevoked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeviceUnpairResult;
  return Object.hash(runtimeType,_this.deviceId,_this.unpaired,_this.cloudIdentityRevoked);
}

@override
String toString() {
  final _this = this as DeviceUnpairResult;
  return 'DeviceUnpairResult(deviceId: ${_this.deviceId}, unpaired: ${_this.unpaired}, cloudIdentityRevoked: ${_this.cloudIdentityRevoked})';
}


}

/// @nodoc
abstract mixin class $DeviceUnpairResultCopyWith<$Res>  {
  factory $DeviceUnpairResultCopyWith(DeviceUnpairResult value, $Res Function(DeviceUnpairResult) _then) = _$DeviceUnpairResultCopyWithImpl;
@useResult
$Res call({
 String deviceId, bool unpaired, bool cloudIdentityRevoked
});




}
/// @nodoc
class _$DeviceUnpairResultCopyWithImpl<$Res>
    implements $DeviceUnpairResultCopyWith<$Res> {
  _$DeviceUnpairResultCopyWithImpl(this._self, this._then);

  final DeviceUnpairResult _self;
  final $Res Function(DeviceUnpairResult) _then;

/// Create a copy of DeviceUnpairResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceId = null,Object? unpaired = null,Object? cloudIdentityRevoked = null,}) {
  return _then(DeviceUnpairResult(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,unpaired: null == unpaired ? _self.unpaired : unpaired // ignore: cast_nullable_to_non_nullable
as bool,cloudIdentityRevoked: null == cloudIdentityRevoked ? _self.cloudIdentityRevoked : cloudIdentityRevoked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceUnpairResult].
extension DeviceUnpairResultPatterns on DeviceUnpairResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceUnpairResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceUnpairResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceUnpairResult value)  $default,){
final _that = this;
switch (_that) {
case _DeviceUnpairResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceUnpairResult value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceUnpairResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String deviceId,  bool unpaired,  bool cloudIdentityRevoked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceUnpairResult() when $default != null:
return $default(_that.deviceId,_that.unpaired,_that.cloudIdentityRevoked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String deviceId,  bool unpaired,  bool cloudIdentityRevoked)  $default,) {final _that = this;
switch (_that) {
case _DeviceUnpairResult():
return $default(_that.deviceId,_that.unpaired,_that.cloudIdentityRevoked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String deviceId,  bool unpaired,  bool cloudIdentityRevoked)?  $default,) {final _that = this;
switch (_that) {
case _DeviceUnpairResult() when $default != null:
return $default(_that.deviceId,_that.unpaired,_that.cloudIdentityRevoked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceUnpairResult implements DeviceUnpairResult {
  const _DeviceUnpairResult({required this.deviceId, required this.unpaired, required this.cloudIdentityRevoked});
  factory _DeviceUnpairResult.fromJson(Map<String, dynamic> json) => _$DeviceUnpairResultFromJson(json);

@override final  String deviceId;
@override final  bool unpaired;
/// `false` when GI Cloud did not confirm revoking the device's identity.
@override final  bool cloudIdentityRevoked;

/// Create a copy of DeviceUnpairResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceUnpairResultCopyWith<_DeviceUnpairResult> get copyWith => __$DeviceUnpairResultCopyWithImpl<_DeviceUnpairResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceUnpairResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceUnpairResult&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.unpaired, unpaired) || other.unpaired == unpaired)&&(identical(other.cloudIdentityRevoked, cloudIdentityRevoked) || other.cloudIdentityRevoked == cloudIdentityRevoked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,deviceId,unpaired,cloudIdentityRevoked);
}

@override
String toString() {
    return 'DeviceUnpairResult(deviceId: $deviceId, unpaired: $unpaired, cloudIdentityRevoked: $cloudIdentityRevoked)';
}


}

/// @nodoc
abstract mixin class _$DeviceUnpairResultCopyWith<$Res> implements $DeviceUnpairResultCopyWith<$Res> {
  factory _$DeviceUnpairResultCopyWith(_DeviceUnpairResult value, $Res Function(_DeviceUnpairResult) _then) = __$DeviceUnpairResultCopyWithImpl;
@override @useResult
$Res call({
 String deviceId, bool unpaired, bool cloudIdentityRevoked
});




}
/// @nodoc
class __$DeviceUnpairResultCopyWithImpl<$Res>
    implements _$DeviceUnpairResultCopyWith<$Res> {
  __$DeviceUnpairResultCopyWithImpl(this._self, this._then);

  final _DeviceUnpairResult _self;
  final $Res Function(_DeviceUnpairResult) _then;

/// Create a copy of DeviceUnpairResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceId = null,Object? unpaired = null,Object? cloudIdentityRevoked = null,}) {
  return _then(_DeviceUnpairResult(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,unpaired: null == unpaired ? _self.unpaired : unpaired // ignore: cast_nullable_to_non_nullable
as bool,cloudIdentityRevoked: null == cloudIdentityRevoked ? _self.cloudIdentityRevoked : cloudIdentityRevoked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
