// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_members.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HomeMember {

 String get userId; String get email;@JsonKey(unknownEnumValue: HomeRole.unknown) HomeRole get role; String? get firstName; String? get lastName;
/// Create a copy of HomeMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeMemberCopyWith<HomeMember> get copyWith => _$HomeMemberCopyWithImpl<HomeMember>(this as HomeMember, _$identity);

  /// Serializes this HomeMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HomeMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeMember&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HomeMember;
  return Object.hash(runtimeType,_this.userId,_this.email,_this.role,_this.firstName,_this.lastName);
}

@override
String toString() {
  final _this = this as HomeMember;
  return 'HomeMember(userId: ${_this.userId}, email: ${_this.email}, role: ${_this.role}, firstName: ${_this.firstName}, lastName: ${_this.lastName})';
}


}

/// @nodoc
abstract mixin class $HomeMemberCopyWith<$Res>  {
  factory $HomeMemberCopyWith(HomeMember value, $Res Function(HomeMember) _then) = _$HomeMemberCopyWithImpl;
@useResult
$Res call({
 String userId, String email,@JsonKey(unknownEnumValue: HomeRole.unknown) HomeRole role, String? firstName, String? lastName
});




}
/// @nodoc
class _$HomeMemberCopyWithImpl<$Res>
    implements $HomeMemberCopyWith<$Res> {
  _$HomeMemberCopyWithImpl(this._self, this._then);

  final HomeMember _self;
  final $Res Function(HomeMember) _then;

/// Create a copy of HomeMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? email = null,Object? role = null,Object? firstName = freezed,Object? lastName = freezed,}) {
  return _then(HomeMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as HomeRole,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeMember].
extension HomeMemberPatterns on HomeMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeMember value)  $default,){
final _that = this;
switch (_that) {
case _HomeMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeMember value)?  $default,){
final _that = this;
switch (_that) {
case _HomeMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String email, @JsonKey(unknownEnumValue: HomeRole.unknown)  HomeRole role,  String? firstName,  String? lastName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeMember() when $default != null:
return $default(_that.userId,_that.email,_that.role,_that.firstName,_that.lastName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String email, @JsonKey(unknownEnumValue: HomeRole.unknown)  HomeRole role,  String? firstName,  String? lastName)  $default,) {final _that = this;
switch (_that) {
case _HomeMember():
return $default(_that.userId,_that.email,_that.role,_that.firstName,_that.lastName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String email, @JsonKey(unknownEnumValue: HomeRole.unknown)  HomeRole role,  String? firstName,  String? lastName)?  $default,) {final _that = this;
switch (_that) {
case _HomeMember() when $default != null:
return $default(_that.userId,_that.email,_that.role,_that.firstName,_that.lastName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeMember extends HomeMember {
  const _HomeMember({required this.userId, required this.email, @JsonKey(unknownEnumValue: HomeRole.unknown) this.role = HomeRole.unknown, this.firstName, this.lastName}): super._();
  factory _HomeMember.fromJson(Map<String, dynamic> json) => _$HomeMemberFromJson(json);

@override final  String userId;
@override final  String email;
@override@JsonKey(unknownEnumValue: HomeRole.unknown) final  HomeRole role;
@override final  String? firstName;
@override final  String? lastName;

/// Create a copy of HomeMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeMemberCopyWith<_HomeMember> get copyWith => __$HomeMemberCopyWithImpl<_HomeMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeMemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeMember&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,email,role,firstName,lastName);
}

@override
String toString() {
    return 'HomeMember(userId: $userId, email: $email, role: $role, firstName: $firstName, lastName: $lastName)';
}


}

/// @nodoc
abstract mixin class _$HomeMemberCopyWith<$Res> implements $HomeMemberCopyWith<$Res> {
  factory _$HomeMemberCopyWith(_HomeMember value, $Res Function(_HomeMember) _then) = __$HomeMemberCopyWithImpl;
@override @useResult
$Res call({
 String userId, String email,@JsonKey(unknownEnumValue: HomeRole.unknown) HomeRole role, String? firstName, String? lastName
});




}
/// @nodoc
class __$HomeMemberCopyWithImpl<$Res>
    implements _$HomeMemberCopyWith<$Res> {
  __$HomeMemberCopyWithImpl(this._self, this._then);

  final _HomeMember _self;
  final $Res Function(_HomeMember) _then;

/// Create a copy of HomeMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? email = null,Object? role = null,Object? firstName = freezed,Object? lastName = freezed,}) {
  return _then(_HomeMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as HomeRole,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AcceptedInvitation {

 String get homeId;@JsonKey(unknownEnumValue: HomeRole.unknown) HomeRole get role;
/// Create a copy of AcceptedInvitation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AcceptedInvitationCopyWith<AcceptedInvitation> get copyWith => _$AcceptedInvitationCopyWithImpl<AcceptedInvitation>(this as AcceptedInvitation, _$identity);

  /// Serializes this AcceptedInvitation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AcceptedInvitation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AcceptedInvitation&&(identical(other.homeId, _this.homeId) || other.homeId == _this.homeId)&&(identical(other.role, _this.role) || other.role == _this.role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AcceptedInvitation;
  return Object.hash(runtimeType,_this.homeId,_this.role);
}

@override
String toString() {
  final _this = this as AcceptedInvitation;
  return 'AcceptedInvitation(homeId: ${_this.homeId}, role: ${_this.role})';
}


}

/// @nodoc
abstract mixin class $AcceptedInvitationCopyWith<$Res>  {
  factory $AcceptedInvitationCopyWith(AcceptedInvitation value, $Res Function(AcceptedInvitation) _then) = _$AcceptedInvitationCopyWithImpl;
@useResult
$Res call({
 String homeId,@JsonKey(unknownEnumValue: HomeRole.unknown) HomeRole role
});




}
/// @nodoc
class _$AcceptedInvitationCopyWithImpl<$Res>
    implements $AcceptedInvitationCopyWith<$Res> {
  _$AcceptedInvitationCopyWithImpl(this._self, this._then);

  final AcceptedInvitation _self;
  final $Res Function(AcceptedInvitation) _then;

/// Create a copy of AcceptedInvitation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? homeId = null,Object? role = null,}) {
  return _then(AcceptedInvitation(
homeId: null == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as HomeRole,
  ));
}

}


/// Adds pattern-matching-related methods to [AcceptedInvitation].
extension AcceptedInvitationPatterns on AcceptedInvitation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AcceptedInvitation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AcceptedInvitation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AcceptedInvitation value)  $default,){
final _that = this;
switch (_that) {
case _AcceptedInvitation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AcceptedInvitation value)?  $default,){
final _that = this;
switch (_that) {
case _AcceptedInvitation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String homeId, @JsonKey(unknownEnumValue: HomeRole.unknown)  HomeRole role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AcceptedInvitation() when $default != null:
return $default(_that.homeId,_that.role);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String homeId, @JsonKey(unknownEnumValue: HomeRole.unknown)  HomeRole role)  $default,) {final _that = this;
switch (_that) {
case _AcceptedInvitation():
return $default(_that.homeId,_that.role);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String homeId, @JsonKey(unknownEnumValue: HomeRole.unknown)  HomeRole role)?  $default,) {final _that = this;
switch (_that) {
case _AcceptedInvitation() when $default != null:
return $default(_that.homeId,_that.role);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AcceptedInvitation implements AcceptedInvitation {
  const _AcceptedInvitation({required this.homeId, @JsonKey(unknownEnumValue: HomeRole.unknown) this.role = HomeRole.unknown});
  factory _AcceptedInvitation.fromJson(Map<String, dynamic> json) => _$AcceptedInvitationFromJson(json);

@override final  String homeId;
@override@JsonKey(unknownEnumValue: HomeRole.unknown) final  HomeRole role;

/// Create a copy of AcceptedInvitation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AcceptedInvitationCopyWith<_AcceptedInvitation> get copyWith => __$AcceptedInvitationCopyWithImpl<_AcceptedInvitation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AcceptedInvitationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AcceptedInvitation&&(identical(other.homeId, homeId) || other.homeId == homeId)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,homeId,role);
}

@override
String toString() {
    return 'AcceptedInvitation(homeId: $homeId, role: $role)';
}


}

/// @nodoc
abstract mixin class _$AcceptedInvitationCopyWith<$Res> implements $AcceptedInvitationCopyWith<$Res> {
  factory _$AcceptedInvitationCopyWith(_AcceptedInvitation value, $Res Function(_AcceptedInvitation) _then) = __$AcceptedInvitationCopyWithImpl;
@override @useResult
$Res call({
 String homeId,@JsonKey(unknownEnumValue: HomeRole.unknown) HomeRole role
});




}
/// @nodoc
class __$AcceptedInvitationCopyWithImpl<$Res>
    implements _$AcceptedInvitationCopyWith<$Res> {
  __$AcceptedInvitationCopyWithImpl(this._self, this._then);

  final _AcceptedInvitation _self;
  final $Res Function(_AcceptedInvitation) _then;

/// Create a copy of AcceptedInvitation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? homeId = null,Object? role = null,}) {
  return _then(_AcceptedInvitation(
homeId: null == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as HomeRole,
  ));
}


}

// dart format on
