// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_context.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeContext {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeContext);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HomeContext()';
}


}

/// @nodoc
class $HomeContextCopyWith<$Res>  {
$HomeContextCopyWith(HomeContext _, $Res Function(HomeContext) __);
}


/// Adds pattern-matching-related methods to [HomeContext].
extension HomeContextPatterns on HomeContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( HomesUnsupported value)?  unsupported,TResult Function( HomesLoading value)?  loading,TResult Function( HomesNone value)?  noHome,TResult Function( HomesNeedSelection value)?  needsSelection,TResult Function( HomesActive value)?  active,TResult Function( HomesUnavailable value)?  unavailable,required TResult orElse(),}){
final _that = this;
switch (_that) {
case HomesUnsupported() when unsupported != null:
return unsupported(_that);case HomesLoading() when loading != null:
return loading(_that);case HomesNone() when noHome != null:
return noHome(_that);case HomesNeedSelection() when needsSelection != null:
return needsSelection(_that);case HomesActive() when active != null:
return active(_that);case HomesUnavailable() when unavailable != null:
return unavailable(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( HomesUnsupported value)  unsupported,required TResult Function( HomesLoading value)  loading,required TResult Function( HomesNone value)  noHome,required TResult Function( HomesNeedSelection value)  needsSelection,required TResult Function( HomesActive value)  active,required TResult Function( HomesUnavailable value)  unavailable,}){
final _that = this;
switch (_that) {
case HomesUnsupported():
return unsupported(_that);case HomesLoading():
return loading(_that);case HomesNone():
return noHome(_that);case HomesNeedSelection():
return needsSelection(_that);case HomesActive():
return active(_that);case HomesUnavailable():
return unavailable(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( HomesUnsupported value)?  unsupported,TResult? Function( HomesLoading value)?  loading,TResult? Function( HomesNone value)?  noHome,TResult? Function( HomesNeedSelection value)?  needsSelection,TResult? Function( HomesActive value)?  active,TResult? Function( HomesUnavailable value)?  unavailable,}){
final _that = this;
switch (_that) {
case HomesUnsupported() when unsupported != null:
return unsupported(_that);case HomesLoading() when loading != null:
return loading(_that);case HomesNone() when noHome != null:
return noHome(_that);case HomesNeedSelection() when needsSelection != null:
return needsSelection(_that);case HomesActive() when active != null:
return active(_that);case HomesUnavailable() when unavailable != null:
return unavailable(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  unsupported,TResult Function()?  loading,TResult Function()?  noHome,TResult Function( List<HomeSummary> homes)?  needsSelection,TResult Function( HomeSummary home,  List<HomeSummary> homes)?  active,TResult Function( HomeSupport knownSupport,  String? rememberedHomeId,  List<HomeSummary> cachedHomes,  ApiFailure? failure)?  unavailable,required TResult orElse(),}) {final _that = this;
switch (_that) {
case HomesUnsupported() when unsupported != null:
return unsupported();case HomesLoading() when loading != null:
return loading();case HomesNone() when noHome != null:
return noHome();case HomesNeedSelection() when needsSelection != null:
return needsSelection(_that.homes);case HomesActive() when active != null:
return active(_that.home,_that.homes);case HomesUnavailable() when unavailable != null:
return unavailable(_that.knownSupport,_that.rememberedHomeId,_that.cachedHomes,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  unsupported,required TResult Function()  loading,required TResult Function()  noHome,required TResult Function( List<HomeSummary> homes)  needsSelection,required TResult Function( HomeSummary home,  List<HomeSummary> homes)  active,required TResult Function( HomeSupport knownSupport,  String? rememberedHomeId,  List<HomeSummary> cachedHomes,  ApiFailure? failure)  unavailable,}) {final _that = this;
switch (_that) {
case HomesUnsupported():
return unsupported();case HomesLoading():
return loading();case HomesNone():
return noHome();case HomesNeedSelection():
return needsSelection(_that.homes);case HomesActive():
return active(_that.home,_that.homes);case HomesUnavailable():
return unavailable(_that.knownSupport,_that.rememberedHomeId,_that.cachedHomes,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  unsupported,TResult? Function()?  loading,TResult? Function()?  noHome,TResult? Function( List<HomeSummary> homes)?  needsSelection,TResult? Function( HomeSummary home,  List<HomeSummary> homes)?  active,TResult? Function( HomeSupport knownSupport,  String? rememberedHomeId,  List<HomeSummary> cachedHomes,  ApiFailure? failure)?  unavailable,}) {final _that = this;
switch (_that) {
case HomesUnsupported() when unsupported != null:
return unsupported();case HomesLoading() when loading != null:
return loading();case HomesNone() when noHome != null:
return noHome();case HomesNeedSelection() when needsSelection != null:
return needsSelection(_that.homes);case HomesActive() when active != null:
return active(_that.home,_that.homes);case HomesUnavailable() when unavailable != null:
return unavailable(_that.knownSupport,_that.rememberedHomeId,_that.cachedHomes,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class HomesUnsupported extends HomeContext {
  const HomesUnsupported(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomesUnsupported);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HomeContext.unsupported()';
}


}




/// @nodoc


class HomesLoading extends HomeContext {
  const HomesLoading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HomeContext.loading()';
}


}




/// @nodoc


class HomesNone extends HomeContext {
  const HomesNone(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomesNone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HomeContext.noHome()';
}


}




/// @nodoc


class HomesNeedSelection extends HomeContext {
  const HomesNeedSelection( List<HomeSummary> homes): _homes = homes,super._();
  

 final  List<HomeSummary> _homes;
 List<HomeSummary> get homes {
  if (_homes is EqualUnmodifiableListView) return _homes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_homes);
}


/// Create a copy of HomeContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomesNeedSelectionCopyWith<HomesNeedSelection> get copyWith => _$HomesNeedSelectionCopyWithImpl<HomesNeedSelection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomesNeedSelection&&const DeepCollectionEquality().equals(other.homes, _homes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_homes));
}

@override
String toString() {
    return 'HomeContext.needsSelection(homes: $homes)';
}


}

/// @nodoc
abstract mixin class $HomesNeedSelectionCopyWith<$Res> implements $HomeContextCopyWith<$Res> {
  factory $HomesNeedSelectionCopyWith(HomesNeedSelection value, $Res Function(HomesNeedSelection) _then) = _$HomesNeedSelectionCopyWithImpl;
@useResult
$Res call({
 List<HomeSummary> homes
});




}
/// @nodoc
class _$HomesNeedSelectionCopyWithImpl<$Res>
    implements $HomesNeedSelectionCopyWith<$Res> {
  _$HomesNeedSelectionCopyWithImpl(this._self, this._then);

  final HomesNeedSelection _self;
  final $Res Function(HomesNeedSelection) _then;

/// Create a copy of HomeContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? homes = null,}) {
  return _then(HomesNeedSelection(
null == homes ? _self._homes : homes // ignore: cast_nullable_to_non_nullable
as List<HomeSummary>,
  ));
}


}

/// @nodoc


class HomesActive extends HomeContext {
  const HomesActive(this.home,  List<HomeSummary> homes): _homes = homes,super._();
  

 final  HomeSummary home;
 final  List<HomeSummary> _homes;
 List<HomeSummary> get homes {
  if (_homes is EqualUnmodifiableListView) return _homes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_homes);
}


/// Create a copy of HomeContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomesActiveCopyWith<HomesActive> get copyWith => _$HomesActiveCopyWithImpl<HomesActive>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomesActive&&(identical(other.home, home) || other.home == home)&&const DeepCollectionEquality().equals(other.homes, _homes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,home,const DeepCollectionEquality().hash(_homes));
}

@override
String toString() {
    return 'HomeContext.active(home: $home, homes: $homes)';
}


}

/// @nodoc
abstract mixin class $HomesActiveCopyWith<$Res> implements $HomeContextCopyWith<$Res> {
  factory $HomesActiveCopyWith(HomesActive value, $Res Function(HomesActive) _then) = _$HomesActiveCopyWithImpl;
@useResult
$Res call({
 HomeSummary home, List<HomeSummary> homes
});


$HomeSummaryCopyWith<$Res> get home;

}
/// @nodoc
class _$HomesActiveCopyWithImpl<$Res>
    implements $HomesActiveCopyWith<$Res> {
  _$HomesActiveCopyWithImpl(this._self, this._then);

  final HomesActive _self;
  final $Res Function(HomesActive) _then;

/// Create a copy of HomeContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? home = null,Object? homes = null,}) {
  return _then(HomesActive(
null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as HomeSummary,null == homes ? _self._homes : homes // ignore: cast_nullable_to_non_nullable
as List<HomeSummary>,
  ));
}

/// Create a copy of HomeContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeSummaryCopyWith<$Res> get home {
  
  return $HomeSummaryCopyWith<$Res>(_self.home, (value) {
    return _then(_self.copyWith(home: value));
  });
}
}

/// @nodoc


class HomesUnavailable extends HomeContext {
  const HomesUnavailable({required this.knownSupport, this.rememberedHomeId,  List<HomeSummary> cachedHomes = const <HomeSummary>[], this.failure}): _cachedHomes = cachedHomes,super._();
  

 final  HomeSupport knownSupport;
 final  String? rememberedHomeId;
 final  List<HomeSummary> _cachedHomes;
@JsonKey() List<HomeSummary> get cachedHomes {
  if (_cachedHomes is EqualUnmodifiableListView) return _cachedHomes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cachedHomes);
}

 final  ApiFailure? failure;

/// Create a copy of HomeContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomesUnavailableCopyWith<HomesUnavailable> get copyWith => _$HomesUnavailableCopyWithImpl<HomesUnavailable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomesUnavailable&&(identical(other.knownSupport, knownSupport) || other.knownSupport == knownSupport)&&(identical(other.rememberedHomeId, rememberedHomeId) || other.rememberedHomeId == rememberedHomeId)&&const DeepCollectionEquality().equals(other.cachedHomes, _cachedHomes)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,knownSupport,rememberedHomeId,const DeepCollectionEquality().hash(_cachedHomes),failure);
}

@override
String toString() {
    return 'HomeContext.unavailable(knownSupport: $knownSupport, rememberedHomeId: $rememberedHomeId, cachedHomes: $cachedHomes, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $HomesUnavailableCopyWith<$Res> implements $HomeContextCopyWith<$Res> {
  factory $HomesUnavailableCopyWith(HomesUnavailable value, $Res Function(HomesUnavailable) _then) = _$HomesUnavailableCopyWithImpl;
@useResult
$Res call({
 HomeSupport knownSupport, String? rememberedHomeId, List<HomeSummary> cachedHomes, ApiFailure? failure
});


$ApiFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$HomesUnavailableCopyWithImpl<$Res>
    implements $HomesUnavailableCopyWith<$Res> {
  _$HomesUnavailableCopyWithImpl(this._self, this._then);

  final HomesUnavailable _self;
  final $Res Function(HomesUnavailable) _then;

/// Create a copy of HomeContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? knownSupport = null,Object? rememberedHomeId = freezed,Object? cachedHomes = null,Object? failure = freezed,}) {
  return _then(HomesUnavailable(
knownSupport: null == knownSupport ? _self.knownSupport : knownSupport // ignore: cast_nullable_to_non_nullable
as HomeSupport,rememberedHomeId: freezed == rememberedHomeId ? _self.rememberedHomeId : rememberedHomeId // ignore: cast_nullable_to_non_nullable
as String?,cachedHomes: null == cachedHomes ? _self._cachedHomes : cachedHomes // ignore: cast_nullable_to_non_nullable
as List<HomeSummary>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ApiFailure?,
  ));
}

/// Create a copy of HomeContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ApiFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $ApiFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc
mixin _$AccessContext {

 UserRole? get instanceRole; HomeContext get homes;
/// Create a copy of AccessContext
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccessContextCopyWith<AccessContext> get copyWith => _$AccessContextCopyWithImpl<AccessContext>(this as AccessContext, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccessContext;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessContext&&(identical(other.instanceRole, _this.instanceRole) || other.instanceRole == _this.instanceRole)&&(identical(other.homes, _this.homes) || other.homes == _this.homes));
}


@override
int get hashCode {
  final _this = this as AccessContext;
  return Object.hash(runtimeType,_this.instanceRole,_this.homes);
}

@override
String toString() {
  final _this = this as AccessContext;
  return 'AccessContext(instanceRole: ${_this.instanceRole}, homes: ${_this.homes})';
}


}

/// @nodoc
abstract mixin class $AccessContextCopyWith<$Res>  {
  factory $AccessContextCopyWith(AccessContext value, $Res Function(AccessContext) _then) = _$AccessContextCopyWithImpl;
@useResult
$Res call({
 UserRole? instanceRole, HomeContext homes
});


$HomeContextCopyWith<$Res> get homes;

}
/// @nodoc
class _$AccessContextCopyWithImpl<$Res>
    implements $AccessContextCopyWith<$Res> {
  _$AccessContextCopyWithImpl(this._self, this._then);

  final AccessContext _self;
  final $Res Function(AccessContext) _then;

/// Create a copy of AccessContext
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? instanceRole = freezed,Object? homes = null,}) {
  return _then(AccessContext(
instanceRole: freezed == instanceRole ? _self.instanceRole : instanceRole // ignore: cast_nullable_to_non_nullable
as UserRole?,homes: null == homes ? _self.homes : homes // ignore: cast_nullable_to_non_nullable
as HomeContext,
  ));
}
/// Create a copy of AccessContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeContextCopyWith<$Res> get homes {
  
  return $HomeContextCopyWith<$Res>(_self.homes, (value) {
    return _then(_self.copyWith(homes: value));
  });
}
}


/// Adds pattern-matching-related methods to [AccessContext].
extension AccessContextPatterns on AccessContext {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccessContext value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccessContext() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccessContext value)  $default,){
final _that = this;
switch (_that) {
case _AccessContext():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccessContext value)?  $default,){
final _that = this;
switch (_that) {
case _AccessContext() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UserRole? instanceRole,  HomeContext homes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccessContext() when $default != null:
return $default(_that.instanceRole,_that.homes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UserRole? instanceRole,  HomeContext homes)  $default,) {final _that = this;
switch (_that) {
case _AccessContext():
return $default(_that.instanceRole,_that.homes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UserRole? instanceRole,  HomeContext homes)?  $default,) {final _that = this;
switch (_that) {
case _AccessContext() when $default != null:
return $default(_that.instanceRole,_that.homes);case _:
  return null;

}
}

}

/// @nodoc


class _AccessContext extends AccessContext {
  const _AccessContext({required this.instanceRole, required this.homes}): super._();
  

@override final  UserRole? instanceRole;
@override final  HomeContext homes;

/// Create a copy of AccessContext
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccessContextCopyWith<_AccessContext> get copyWith => __$AccessContextCopyWithImpl<_AccessContext>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccessContext&&(identical(other.instanceRole, instanceRole) || other.instanceRole == instanceRole)&&(identical(other.homes, homes) || other.homes == homes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,instanceRole,homes);
}

@override
String toString() {
    return 'AccessContext(instanceRole: $instanceRole, homes: $homes)';
}


}

/// @nodoc
abstract mixin class _$AccessContextCopyWith<$Res> implements $AccessContextCopyWith<$Res> {
  factory _$AccessContextCopyWith(_AccessContext value, $Res Function(_AccessContext) _then) = __$AccessContextCopyWithImpl;
@override @useResult
$Res call({
 UserRole? instanceRole, HomeContext homes
});


@override $HomeContextCopyWith<$Res> get homes;

}
/// @nodoc
class __$AccessContextCopyWithImpl<$Res>
    implements _$AccessContextCopyWith<$Res> {
  __$AccessContextCopyWithImpl(this._self, this._then);

  final _AccessContext _self;
  final $Res Function(_AccessContext) _then;

/// Create a copy of AccessContext
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? instanceRole = freezed,Object? homes = null,}) {
  return _then(_AccessContext(
instanceRole: freezed == instanceRole ? _self.instanceRole : instanceRole // ignore: cast_nullable_to_non_nullable
as UserRole?,homes: null == homes ? _self.homes : homes // ignore: cast_nullable_to_non_nullable
as HomeContext,
  ));
}

/// Create a copy of AccessContext
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeContextCopyWith<$Res> get homes {
  
  return $HomeContextCopyWith<$Res>(_self.homes, (value) {
    return _then(_self.copyWith(homes: value));
  });
}
}

// dart format on
