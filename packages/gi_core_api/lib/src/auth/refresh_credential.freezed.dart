// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'refresh_credential.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RefreshCredential {

 String get value; DateTime get obtainedAt;@JsonKey(unknownEnumValue: RefreshTransport.cookie) RefreshTransport get transport;/// Name of the cookie the token is also sent as.
 String get name; String get path;/// Wall-clock end of the session, which counts from login and is not
/// extended by a rotation; `null` when the server did not say.
 DateTime? get absoluteExpiry;/// Incremented on every rotation; helps diagnose write-ahead issues.
 int get generation;
/// Create a copy of RefreshCredential
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefreshCredentialCopyWith<RefreshCredential> get copyWith => _$RefreshCredentialCopyWithImpl<RefreshCredential>(this as RefreshCredential, _$identity);

  /// Serializes this RefreshCredential to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RefreshCredential;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RefreshCredential&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.obtainedAt, _this.obtainedAt) || other.obtainedAt == _this.obtainedAt)&&(identical(other.transport, _this.transport) || other.transport == _this.transport)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.absoluteExpiry, _this.absoluteExpiry) || other.absoluteExpiry == _this.absoluteExpiry)&&(identical(other.generation, _this.generation) || other.generation == _this.generation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RefreshCredential;
  return Object.hash(runtimeType,_this.value,_this.obtainedAt,_this.transport,_this.name,_this.path,_this.absoluteExpiry,_this.generation);
}



}

/// @nodoc
abstract mixin class $RefreshCredentialCopyWith<$Res>  {
  factory $RefreshCredentialCopyWith(RefreshCredential value, $Res Function(RefreshCredential) _then) = _$RefreshCredentialCopyWithImpl;
@useResult
$Res call({
 String value, DateTime obtainedAt,@JsonKey(unknownEnumValue: RefreshTransport.cookie) RefreshTransport transport, String name, String path, DateTime? absoluteExpiry, int generation
});




}
/// @nodoc
class _$RefreshCredentialCopyWithImpl<$Res>
    implements $RefreshCredentialCopyWith<$Res> {
  _$RefreshCredentialCopyWithImpl(this._self, this._then);

  final RefreshCredential _self;
  final $Res Function(RefreshCredential) _then;

/// Create a copy of RefreshCredential
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? obtainedAt = null,Object? transport = null,Object? name = null,Object? path = null,Object? absoluteExpiry = freezed,Object? generation = null,}) {
  return _then(RefreshCredential(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,obtainedAt: null == obtainedAt ? _self.obtainedAt : obtainedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transport: null == transport ? _self.transport : transport // ignore: cast_nullable_to_non_nullable
as RefreshTransport,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,absoluteExpiry: freezed == absoluteExpiry ? _self.absoluteExpiry : absoluteExpiry // ignore: cast_nullable_to_non_nullable
as DateTime?,generation: null == generation ? _self.generation : generation // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RefreshCredential].
extension RefreshCredentialPatterns on RefreshCredential {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RefreshCredential value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RefreshCredential() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RefreshCredential value)  $default,){
final _that = this;
switch (_that) {
case _RefreshCredential():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RefreshCredential value)?  $default,){
final _that = this;
switch (_that) {
case _RefreshCredential() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String value,  DateTime obtainedAt, @JsonKey(unknownEnumValue: RefreshTransport.cookie)  RefreshTransport transport,  String name,  String path,  DateTime? absoluteExpiry,  int generation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RefreshCredential() when $default != null:
return $default(_that.value,_that.obtainedAt,_that.transport,_that.name,_that.path,_that.absoluteExpiry,_that.generation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String value,  DateTime obtainedAt, @JsonKey(unknownEnumValue: RefreshTransport.cookie)  RefreshTransport transport,  String name,  String path,  DateTime? absoluteExpiry,  int generation)  $default,) {final _that = this;
switch (_that) {
case _RefreshCredential():
return $default(_that.value,_that.obtainedAt,_that.transport,_that.name,_that.path,_that.absoluteExpiry,_that.generation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String value,  DateTime obtainedAt, @JsonKey(unknownEnumValue: RefreshTransport.cookie)  RefreshTransport transport,  String name,  String path,  DateTime? absoluteExpiry,  int generation)?  $default,) {final _that = this;
switch (_that) {
case _RefreshCredential() when $default != null:
return $default(_that.value,_that.obtainedAt,_that.transport,_that.name,_that.path,_that.absoluteExpiry,_that.generation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RefreshCredential extends RefreshCredential {
  const _RefreshCredential({required this.value, required this.obtainedAt, @JsonKey(unknownEnumValue: RefreshTransport.cookie) this.transport = RefreshTransport.cookie, this.name = 'gi_refresh_token', this.path = '/api/v1/auth/refresh', this.absoluteExpiry, this.generation = 0}): super._();
  factory _RefreshCredential.fromJson(Map<String, dynamic> json) => _$RefreshCredentialFromJson(json);

@override final  String value;
@override final  DateTime obtainedAt;
@override@JsonKey(unknownEnumValue: RefreshTransport.cookie) final  RefreshTransport transport;
/// Name of the cookie the token is also sent as.
@override@JsonKey() final  String name;
@override@JsonKey() final  String path;
/// Wall-clock end of the session, which counts from login and is not
/// extended by a rotation; `null` when the server did not say.
@override final  DateTime? absoluteExpiry;
/// Incremented on every rotation; helps diagnose write-ahead issues.
@override@JsonKey() final  int generation;

/// Create a copy of RefreshCredential
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefreshCredentialCopyWith<_RefreshCredential> get copyWith => __$RefreshCredentialCopyWithImpl<_RefreshCredential>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RefreshCredentialToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefreshCredential&&(identical(other.value, value) || other.value == value)&&(identical(other.obtainedAt, obtainedAt) || other.obtainedAt == obtainedAt)&&(identical(other.transport, transport) || other.transport == transport)&&(identical(other.name, name) || other.name == name)&&(identical(other.path, path) || other.path == path)&&(identical(other.absoluteExpiry, absoluteExpiry) || other.absoluteExpiry == absoluteExpiry)&&(identical(other.generation, generation) || other.generation == generation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,obtainedAt,transport,name,path,absoluteExpiry,generation);
}



}

/// @nodoc
abstract mixin class _$RefreshCredentialCopyWith<$Res> implements $RefreshCredentialCopyWith<$Res> {
  factory _$RefreshCredentialCopyWith(_RefreshCredential value, $Res Function(_RefreshCredential) _then) = __$RefreshCredentialCopyWithImpl;
@override @useResult
$Res call({
 String value, DateTime obtainedAt,@JsonKey(unknownEnumValue: RefreshTransport.cookie) RefreshTransport transport, String name, String path, DateTime? absoluteExpiry, int generation
});




}
/// @nodoc
class __$RefreshCredentialCopyWithImpl<$Res>
    implements _$RefreshCredentialCopyWith<$Res> {
  __$RefreshCredentialCopyWithImpl(this._self, this._then);

  final _RefreshCredential _self;
  final $Res Function(_RefreshCredential) _then;

/// Create a copy of RefreshCredential
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? obtainedAt = null,Object? transport = null,Object? name = null,Object? path = null,Object? absoluteExpiry = freezed,Object? generation = null,}) {
  return _then(_RefreshCredential(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,obtainedAt: null == obtainedAt ? _self.obtainedAt : obtainedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transport: null == transport ? _self.transport : transport // ignore: cast_nullable_to_non_nullable
as RefreshTransport,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,absoluteExpiry: freezed == absoluteExpiry ? _self.absoluteExpiry : absoluteExpiry // ignore: cast_nullable_to_non_nullable
as DateTime?,generation: null == generation ? _self.generation : generation // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
