// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'push_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RegisterPushRequest {

 String get appInstallId; PushPlatform get platform; PushProvider get provider; String get token;@JsonKey(includeIfNull: false) String? get appVersion;@JsonKey(includeIfNull: false) String? get locale;
/// Create a copy of RegisterPushRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegisterPushRequestCopyWith<RegisterPushRequest> get copyWith => _$RegisterPushRequestCopyWithImpl<RegisterPushRequest>(this as RegisterPushRequest, _$identity);

  /// Serializes this RegisterPushRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RegisterPushRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegisterPushRequest&&(identical(other.appInstallId, _this.appInstallId) || other.appInstallId == _this.appInstallId)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.token, _this.token) || other.token == _this.token)&&(identical(other.appVersion, _this.appVersion) || other.appVersion == _this.appVersion)&&(identical(other.locale, _this.locale) || other.locale == _this.locale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RegisterPushRequest;
  return Object.hash(runtimeType,_this.appInstallId,_this.platform,_this.provider,_this.token,_this.appVersion,_this.locale);
}

@override
String toString() {
  final _this = this as RegisterPushRequest;
  return 'RegisterPushRequest(appInstallId: ${_this.appInstallId}, platform: ${_this.platform}, provider: ${_this.provider}, token: ${_this.token}, appVersion: ${_this.appVersion}, locale: ${_this.locale})';
}


}

/// @nodoc
abstract mixin class $RegisterPushRequestCopyWith<$Res>  {
  factory $RegisterPushRequestCopyWith(RegisterPushRequest value, $Res Function(RegisterPushRequest) _then) = _$RegisterPushRequestCopyWithImpl;
@useResult
$Res call({
 String appInstallId, PushPlatform platform, PushProvider provider, String token,@JsonKey(includeIfNull: false) String? appVersion,@JsonKey(includeIfNull: false) String? locale
});




}
/// @nodoc
class _$RegisterPushRequestCopyWithImpl<$Res>
    implements $RegisterPushRequestCopyWith<$Res> {
  _$RegisterPushRequestCopyWithImpl(this._self, this._then);

  final RegisterPushRequest _self;
  final $Res Function(RegisterPushRequest) _then;

/// Create a copy of RegisterPushRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appInstallId = null,Object? platform = null,Object? provider = null,Object? token = null,Object? appVersion = freezed,Object? locale = freezed,}) {
  return _then(RegisterPushRequest(
appInstallId: null == appInstallId ? _self.appInstallId : appInstallId // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as PushPlatform,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as PushProvider,token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RegisterPushRequest].
extension RegisterPushRequestPatterns on RegisterPushRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegisterPushRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegisterPushRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegisterPushRequest value)  $default,){
final _that = this;
switch (_that) {
case _RegisterPushRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegisterPushRequest value)?  $default,){
final _that = this;
switch (_that) {
case _RegisterPushRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String appInstallId,  PushPlatform platform,  PushProvider provider,  String token, @JsonKey(includeIfNull: false)  String? appVersion, @JsonKey(includeIfNull: false)  String? locale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegisterPushRequest() when $default != null:
return $default(_that.appInstallId,_that.platform,_that.provider,_that.token,_that.appVersion,_that.locale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String appInstallId,  PushPlatform platform,  PushProvider provider,  String token, @JsonKey(includeIfNull: false)  String? appVersion, @JsonKey(includeIfNull: false)  String? locale)  $default,) {final _that = this;
switch (_that) {
case _RegisterPushRequest():
return $default(_that.appInstallId,_that.platform,_that.provider,_that.token,_that.appVersion,_that.locale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String appInstallId,  PushPlatform platform,  PushProvider provider,  String token, @JsonKey(includeIfNull: false)  String? appVersion, @JsonKey(includeIfNull: false)  String? locale)?  $default,) {final _that = this;
switch (_that) {
case _RegisterPushRequest() when $default != null:
return $default(_that.appInstallId,_that.platform,_that.provider,_that.token,_that.appVersion,_that.locale);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RegisterPushRequest implements RegisterPushRequest {
  const _RegisterPushRequest({required this.appInstallId, required this.platform, required this.provider, required this.token, @JsonKey(includeIfNull: false) this.appVersion, @JsonKey(includeIfNull: false) this.locale});
  factory _RegisterPushRequest.fromJson(Map<String, dynamic> json) => _$RegisterPushRequestFromJson(json);

@override final  String appInstallId;
@override final  PushPlatform platform;
@override final  PushProvider provider;
@override final  String token;
@override@JsonKey(includeIfNull: false) final  String? appVersion;
@override@JsonKey(includeIfNull: false) final  String? locale;

/// Create a copy of RegisterPushRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegisterPushRequestCopyWith<_RegisterPushRequest> get copyWith => __$RegisterPushRequestCopyWithImpl<_RegisterPushRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegisterPushRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegisterPushRequest&&(identical(other.appInstallId, appInstallId) || other.appInstallId == appInstallId)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.token, token) || other.token == token)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.locale, locale) || other.locale == locale));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,appInstallId,platform,provider,token,appVersion,locale);
}

@override
String toString() {
    return 'RegisterPushRequest(appInstallId: $appInstallId, platform: $platform, provider: $provider, token: $token, appVersion: $appVersion, locale: $locale)';
}


}

/// @nodoc
abstract mixin class _$RegisterPushRequestCopyWith<$Res> implements $RegisterPushRequestCopyWith<$Res> {
  factory _$RegisterPushRequestCopyWith(_RegisterPushRequest value, $Res Function(_RegisterPushRequest) _then) = __$RegisterPushRequestCopyWithImpl;
@override @useResult
$Res call({
 String appInstallId, PushPlatform platform, PushProvider provider, String token,@JsonKey(includeIfNull: false) String? appVersion,@JsonKey(includeIfNull: false) String? locale
});




}
/// @nodoc
class __$RegisterPushRequestCopyWithImpl<$Res>
    implements _$RegisterPushRequestCopyWith<$Res> {
  __$RegisterPushRequestCopyWithImpl(this._self, this._then);

  final _RegisterPushRequest _self;
  final $Res Function(_RegisterPushRequest) _then;

/// Create a copy of RegisterPushRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appInstallId = null,Object? platform = null,Object? provider = null,Object? token = null,Object? appVersion = freezed,Object? locale = freezed,}) {
  return _then(_RegisterPushRequest(
appInstallId: null == appInstallId ? _self.appInstallId : appInstallId // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as PushPlatform,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as PushProvider,token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PushInstallation {

 String get id; String get appInstallId;@JsonKey(unknownEnumValue: PushPlatform.unknown) PushPlatform get platform;@JsonKey(unknownEnumValue: PushProvider.unknown) PushProvider get provider; DateTime get lastSeenAt; bool get invalidated; String? get appVersion;
/// Create a copy of PushInstallation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushInstallationCopyWith<PushInstallation> get copyWith => _$PushInstallationCopyWithImpl<PushInstallation>(this as PushInstallation, _$identity);

  /// Serializes this PushInstallation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PushInstallation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushInstallation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.appInstallId, _this.appInstallId) || other.appInstallId == _this.appInstallId)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.lastSeenAt, _this.lastSeenAt) || other.lastSeenAt == _this.lastSeenAt)&&(identical(other.invalidated, _this.invalidated) || other.invalidated == _this.invalidated)&&(identical(other.appVersion, _this.appVersion) || other.appVersion == _this.appVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PushInstallation;
  return Object.hash(runtimeType,_this.id,_this.appInstallId,_this.platform,_this.provider,_this.lastSeenAt,_this.invalidated,_this.appVersion);
}

@override
String toString() {
  final _this = this as PushInstallation;
  return 'PushInstallation(id: ${_this.id}, appInstallId: ${_this.appInstallId}, platform: ${_this.platform}, provider: ${_this.provider}, lastSeenAt: ${_this.lastSeenAt}, invalidated: ${_this.invalidated}, appVersion: ${_this.appVersion})';
}


}

/// @nodoc
abstract mixin class $PushInstallationCopyWith<$Res>  {
  factory $PushInstallationCopyWith(PushInstallation value, $Res Function(PushInstallation) _then) = _$PushInstallationCopyWithImpl;
@useResult
$Res call({
 String id, String appInstallId,@JsonKey(unknownEnumValue: PushPlatform.unknown) PushPlatform platform,@JsonKey(unknownEnumValue: PushProvider.unknown) PushProvider provider, DateTime lastSeenAt, bool invalidated, String? appVersion
});




}
/// @nodoc
class _$PushInstallationCopyWithImpl<$Res>
    implements $PushInstallationCopyWith<$Res> {
  _$PushInstallationCopyWithImpl(this._self, this._then);

  final PushInstallation _self;
  final $Res Function(PushInstallation) _then;

/// Create a copy of PushInstallation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? appInstallId = null,Object? platform = null,Object? provider = null,Object? lastSeenAt = null,Object? invalidated = null,Object? appVersion = freezed,}) {
  return _then(PushInstallation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,appInstallId: null == appInstallId ? _self.appInstallId : appInstallId // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as PushPlatform,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as PushProvider,lastSeenAt: null == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime,invalidated: null == invalidated ? _self.invalidated : invalidated // ignore: cast_nullable_to_non_nullable
as bool,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PushInstallation].
extension PushInstallationPatterns on PushInstallation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PushInstallation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PushInstallation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PushInstallation value)  $default,){
final _that = this;
switch (_that) {
case _PushInstallation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PushInstallation value)?  $default,){
final _that = this;
switch (_that) {
case _PushInstallation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String appInstallId, @JsonKey(unknownEnumValue: PushPlatform.unknown)  PushPlatform platform, @JsonKey(unknownEnumValue: PushProvider.unknown)  PushProvider provider,  DateTime lastSeenAt,  bool invalidated,  String? appVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PushInstallation() when $default != null:
return $default(_that.id,_that.appInstallId,_that.platform,_that.provider,_that.lastSeenAt,_that.invalidated,_that.appVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String appInstallId, @JsonKey(unknownEnumValue: PushPlatform.unknown)  PushPlatform platform, @JsonKey(unknownEnumValue: PushProvider.unknown)  PushProvider provider,  DateTime lastSeenAt,  bool invalidated,  String? appVersion)  $default,) {final _that = this;
switch (_that) {
case _PushInstallation():
return $default(_that.id,_that.appInstallId,_that.platform,_that.provider,_that.lastSeenAt,_that.invalidated,_that.appVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String appInstallId, @JsonKey(unknownEnumValue: PushPlatform.unknown)  PushPlatform platform, @JsonKey(unknownEnumValue: PushProvider.unknown)  PushProvider provider,  DateTime lastSeenAt,  bool invalidated,  String? appVersion)?  $default,) {final _that = this;
switch (_that) {
case _PushInstallation() when $default != null:
return $default(_that.id,_that.appInstallId,_that.platform,_that.provider,_that.lastSeenAt,_that.invalidated,_that.appVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PushInstallation implements PushInstallation {
  const _PushInstallation({required this.id, required this.appInstallId, @JsonKey(unknownEnumValue: PushPlatform.unknown) required this.platform, @JsonKey(unknownEnumValue: PushProvider.unknown) required this.provider, required this.lastSeenAt, required this.invalidated, this.appVersion});
  factory _PushInstallation.fromJson(Map<String, dynamic> json) => _$PushInstallationFromJson(json);

@override final  String id;
@override final  String appInstallId;
@override@JsonKey(unknownEnumValue: PushPlatform.unknown) final  PushPlatform platform;
@override@JsonKey(unknownEnumValue: PushProvider.unknown) final  PushProvider provider;
@override final  DateTime lastSeenAt;
@override final  bool invalidated;
@override final  String? appVersion;

/// Create a copy of PushInstallation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PushInstallationCopyWith<_PushInstallation> get copyWith => __$PushInstallationCopyWithImpl<_PushInstallation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PushInstallationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PushInstallation&&(identical(other.id, id) || other.id == id)&&(identical(other.appInstallId, appInstallId) || other.appInstallId == appInstallId)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt)&&(identical(other.invalidated, invalidated) || other.invalidated == invalidated)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,appInstallId,platform,provider,lastSeenAt,invalidated,appVersion);
}

@override
String toString() {
    return 'PushInstallation(id: $id, appInstallId: $appInstallId, platform: $platform, provider: $provider, lastSeenAt: $lastSeenAt, invalidated: $invalidated, appVersion: $appVersion)';
}


}

/// @nodoc
abstract mixin class _$PushInstallationCopyWith<$Res> implements $PushInstallationCopyWith<$Res> {
  factory _$PushInstallationCopyWith(_PushInstallation value, $Res Function(_PushInstallation) _then) = __$PushInstallationCopyWithImpl;
@override @useResult
$Res call({
 String id, String appInstallId,@JsonKey(unknownEnumValue: PushPlatform.unknown) PushPlatform platform,@JsonKey(unknownEnumValue: PushProvider.unknown) PushProvider provider, DateTime lastSeenAt, bool invalidated, String? appVersion
});




}
/// @nodoc
class __$PushInstallationCopyWithImpl<$Res>
    implements _$PushInstallationCopyWith<$Res> {
  __$PushInstallationCopyWithImpl(this._self, this._then);

  final _PushInstallation _self;
  final $Res Function(_PushInstallation) _then;

/// Create a copy of PushInstallation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? appInstallId = null,Object? platform = null,Object? provider = null,Object? lastSeenAt = null,Object? invalidated = null,Object? appVersion = freezed,}) {
  return _then(_PushInstallation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,appInstallId: null == appInstallId ? _self.appInstallId : appInstallId // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as PushPlatform,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as PushProvider,lastSeenAt: null == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime,invalidated: null == invalidated ? _self.invalidated : invalidated // ignore: cast_nullable_to_non_nullable
as bool,appVersion: freezed == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PushTestResult {

 bool get accepted; String? get providerMessageId; String? get error; String? get kind; String? get hint;
/// Create a copy of PushTestResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushTestResultCopyWith<PushTestResult> get copyWith => _$PushTestResultCopyWithImpl<PushTestResult>(this as PushTestResult, _$identity);

  /// Serializes this PushTestResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PushTestResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushTestResult&&(identical(other.accepted, _this.accepted) || other.accepted == _this.accepted)&&(identical(other.providerMessageId, _this.providerMessageId) || other.providerMessageId == _this.providerMessageId)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.hint, _this.hint) || other.hint == _this.hint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PushTestResult;
  return Object.hash(runtimeType,_this.accepted,_this.providerMessageId,_this.error,_this.kind,_this.hint);
}

@override
String toString() {
  final _this = this as PushTestResult;
  return 'PushTestResult(accepted: ${_this.accepted}, providerMessageId: ${_this.providerMessageId}, error: ${_this.error}, kind: ${_this.kind}, hint: ${_this.hint})';
}


}

/// @nodoc
abstract mixin class $PushTestResultCopyWith<$Res>  {
  factory $PushTestResultCopyWith(PushTestResult value, $Res Function(PushTestResult) _then) = _$PushTestResultCopyWithImpl;
@useResult
$Res call({
 bool accepted, String? providerMessageId, String? error, String? kind, String? hint
});




}
/// @nodoc
class _$PushTestResultCopyWithImpl<$Res>
    implements $PushTestResultCopyWith<$Res> {
  _$PushTestResultCopyWithImpl(this._self, this._then);

  final PushTestResult _self;
  final $Res Function(PushTestResult) _then;

/// Create a copy of PushTestResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accepted = null,Object? providerMessageId = freezed,Object? error = freezed,Object? kind = freezed,Object? hint = freezed,}) {
  return _then(PushTestResult(
accepted: null == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool,providerMessageId: freezed == providerMessageId ? _self.providerMessageId : providerMessageId // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PushTestResult].
extension PushTestResultPatterns on PushTestResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PushTestResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PushTestResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PushTestResult value)  $default,){
final _that = this;
switch (_that) {
case _PushTestResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PushTestResult value)?  $default,){
final _that = this;
switch (_that) {
case _PushTestResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool accepted,  String? providerMessageId,  String? error,  String? kind,  String? hint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PushTestResult() when $default != null:
return $default(_that.accepted,_that.providerMessageId,_that.error,_that.kind,_that.hint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool accepted,  String? providerMessageId,  String? error,  String? kind,  String? hint)  $default,) {final _that = this;
switch (_that) {
case _PushTestResult():
return $default(_that.accepted,_that.providerMessageId,_that.error,_that.kind,_that.hint);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool accepted,  String? providerMessageId,  String? error,  String? kind,  String? hint)?  $default,) {final _that = this;
switch (_that) {
case _PushTestResult() when $default != null:
return $default(_that.accepted,_that.providerMessageId,_that.error,_that.kind,_that.hint);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PushTestResult extends PushTestResult {
  const _PushTestResult({required this.accepted, this.providerMessageId, this.error, this.kind, this.hint}): super._();
  factory _PushTestResult.fromJson(Map<String, dynamic> json) => _$PushTestResultFromJson(json);

@override final  bool accepted;
@override final  String? providerMessageId;
@override final  String? error;
@override final  String? kind;
@override final  String? hint;

/// Create a copy of PushTestResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PushTestResultCopyWith<_PushTestResult> get copyWith => __$PushTestResultCopyWithImpl<_PushTestResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PushTestResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PushTestResult&&(identical(other.accepted, accepted) || other.accepted == accepted)&&(identical(other.providerMessageId, providerMessageId) || other.providerMessageId == providerMessageId)&&(identical(other.error, error) || other.error == error)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.hint, hint) || other.hint == hint));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accepted,providerMessageId,error,kind,hint);
}

@override
String toString() {
    return 'PushTestResult(accepted: $accepted, providerMessageId: $providerMessageId, error: $error, kind: $kind, hint: $hint)';
}


}

/// @nodoc
abstract mixin class _$PushTestResultCopyWith<$Res> implements $PushTestResultCopyWith<$Res> {
  factory _$PushTestResultCopyWith(_PushTestResult value, $Res Function(_PushTestResult) _then) = __$PushTestResultCopyWithImpl;
@override @useResult
$Res call({
 bool accepted, String? providerMessageId, String? error, String? kind, String? hint
});




}
/// @nodoc
class __$PushTestResultCopyWithImpl<$Res>
    implements _$PushTestResultCopyWith<$Res> {
  __$PushTestResultCopyWithImpl(this._self, this._then);

  final _PushTestResult _self;
  final $Res Function(_PushTestResult) _then;

/// Create a copy of PushTestResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accepted = null,Object? providerMessageId = freezed,Object? error = freezed,Object? kind = freezed,Object? hint = freezed,}) {
  return _then(_PushTestResult(
accepted: null == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool,providerMessageId: freezed == providerMessageId ? _self.providerMessageId : providerMessageId // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
