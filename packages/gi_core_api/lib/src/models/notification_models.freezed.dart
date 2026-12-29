// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppNotification {

 String get id;@JsonKey(unknownEnumValue: NotificationCategory.unknown) NotificationCategory get category;@JsonKey(unknownEnumValue: NotificationSeverity.unknown) NotificationSeverity get severity; String get source; String get type; String get title; DateTime get firstOccurredAt; DateTime get lastOccurredAt; bool get read; String get body; String? get homeId; Map<String, Object?> get params; String? get deviceId; String? get entityId; String? get automationRuleId; int get occurrenceCount; DateTime? get resolvedAt; String? get resolvedNote; DateTime? get readAt;
/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppNotificationCopyWith<AppNotification> get copyWith => _$AppNotificationCopyWithImpl<AppNotification>(this as AppNotification, _$identity);

  /// Serializes this AppNotification to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppNotification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppNotification&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.severity, _this.severity) || other.severity == _this.severity)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.firstOccurredAt, _this.firstOccurredAt) || other.firstOccurredAt == _this.firstOccurredAt)&&(identical(other.lastOccurredAt, _this.lastOccurredAt) || other.lastOccurredAt == _this.lastOccurredAt)&&(identical(other.read, _this.read) || other.read == _this.read)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.homeId, _this.homeId) || other.homeId == _this.homeId)&&const DeepCollectionEquality().equals(other.params, _this.params)&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.entityId, _this.entityId) || other.entityId == _this.entityId)&&(identical(other.automationRuleId, _this.automationRuleId) || other.automationRuleId == _this.automationRuleId)&&(identical(other.occurrenceCount, _this.occurrenceCount) || other.occurrenceCount == _this.occurrenceCount)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt)&&(identical(other.resolvedNote, _this.resolvedNote) || other.resolvedNote == _this.resolvedNote)&&(identical(other.readAt, _this.readAt) || other.readAt == _this.readAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppNotification;
  return Object.hashAll([runtimeType,_this.id,_this.category,_this.severity,_this.source,_this.type,_this.title,_this.firstOccurredAt,_this.lastOccurredAt,_this.read,_this.body,_this.homeId,const DeepCollectionEquality().hash(_this.params),_this.deviceId,_this.entityId,_this.automationRuleId,_this.occurrenceCount,_this.resolvedAt,_this.resolvedNote,_this.readAt]);
}

@override
String toString() {
  final _this = this as AppNotification;
  return 'AppNotification(id: ${_this.id}, category: ${_this.category}, severity: ${_this.severity}, source: ${_this.source}, type: ${_this.type}, title: ${_this.title}, firstOccurredAt: ${_this.firstOccurredAt}, lastOccurredAt: ${_this.lastOccurredAt}, read: ${_this.read}, body: ${_this.body}, homeId: ${_this.homeId}, params: ${_this.params}, deviceId: ${_this.deviceId}, entityId: ${_this.entityId}, automationRuleId: ${_this.automationRuleId}, occurrenceCount: ${_this.occurrenceCount}, resolvedAt: ${_this.resolvedAt}, resolvedNote: ${_this.resolvedNote}, readAt: ${_this.readAt})';
}


}

/// @nodoc
abstract mixin class $AppNotificationCopyWith<$Res>  {
  factory $AppNotificationCopyWith(AppNotification value, $Res Function(AppNotification) _then) = _$AppNotificationCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: NotificationCategory.unknown) NotificationCategory category,@JsonKey(unknownEnumValue: NotificationSeverity.unknown) NotificationSeverity severity, String source, String type, String title, DateTime firstOccurredAt, DateTime lastOccurredAt, bool read, String body, String? homeId, Map<String, Object?> params, String? deviceId, String? entityId, String? automationRuleId, int occurrenceCount, DateTime? resolvedAt, String? resolvedNote, DateTime? readAt
});




}
/// @nodoc
class _$AppNotificationCopyWithImpl<$Res>
    implements $AppNotificationCopyWith<$Res> {
  _$AppNotificationCopyWithImpl(this._self, this._then);

  final AppNotification _self;
  final $Res Function(AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? severity = null,Object? source = null,Object? type = null,Object? title = null,Object? firstOccurredAt = null,Object? lastOccurredAt = null,Object? read = null,Object? body = null,Object? homeId = freezed,Object? params = null,Object? deviceId = freezed,Object? entityId = freezed,Object? automationRuleId = freezed,Object? occurrenceCount = null,Object? resolvedAt = freezed,Object? resolvedNote = freezed,Object? readAt = freezed,}) {
  return _then(AppNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NotificationCategory,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as NotificationSeverity,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,firstOccurredAt: null == firstOccurredAt ? _self.firstOccurredAt : firstOccurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastOccurredAt: null == lastOccurredAt ? _self.lastOccurredAt : lastOccurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,homeId: freezed == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String?,params: null == params ? _self.params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,deviceId: freezed == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,entityId: freezed == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String?,automationRuleId: freezed == automationRuleId ? _self.automationRuleId : automationRuleId // ignore: cast_nullable_to_non_nullable
as String?,occurrenceCount: null == occurrenceCount ? _self.occurrenceCount : occurrenceCount // ignore: cast_nullable_to_non_nullable
as int,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resolvedNote: freezed == resolvedNote ? _self.resolvedNote : resolvedNote // ignore: cast_nullable_to_non_nullable
as String?,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppNotification].
extension AppNotificationPatterns on AppNotification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppNotification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppNotification value)  $default,){
final _that = this;
switch (_that) {
case _AppNotification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppNotification value)?  $default,){
final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: NotificationCategory.unknown)  NotificationCategory category, @JsonKey(unknownEnumValue: NotificationSeverity.unknown)  NotificationSeverity severity,  String source,  String type,  String title,  DateTime firstOccurredAt,  DateTime lastOccurredAt,  bool read,  String body,  String? homeId,  Map<String, Object?> params,  String? deviceId,  String? entityId,  String? automationRuleId,  int occurrenceCount,  DateTime? resolvedAt,  String? resolvedNote,  DateTime? readAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.category,_that.severity,_that.source,_that.type,_that.title,_that.firstOccurredAt,_that.lastOccurredAt,_that.read,_that.body,_that.homeId,_that.params,_that.deviceId,_that.entityId,_that.automationRuleId,_that.occurrenceCount,_that.resolvedAt,_that.resolvedNote,_that.readAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: NotificationCategory.unknown)  NotificationCategory category, @JsonKey(unknownEnumValue: NotificationSeverity.unknown)  NotificationSeverity severity,  String source,  String type,  String title,  DateTime firstOccurredAt,  DateTime lastOccurredAt,  bool read,  String body,  String? homeId,  Map<String, Object?> params,  String? deviceId,  String? entityId,  String? automationRuleId,  int occurrenceCount,  DateTime? resolvedAt,  String? resolvedNote,  DateTime? readAt)  $default,) {final _that = this;
switch (_that) {
case _AppNotification():
return $default(_that.id,_that.category,_that.severity,_that.source,_that.type,_that.title,_that.firstOccurredAt,_that.lastOccurredAt,_that.read,_that.body,_that.homeId,_that.params,_that.deviceId,_that.entityId,_that.automationRuleId,_that.occurrenceCount,_that.resolvedAt,_that.resolvedNote,_that.readAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: NotificationCategory.unknown)  NotificationCategory category, @JsonKey(unknownEnumValue: NotificationSeverity.unknown)  NotificationSeverity severity,  String source,  String type,  String title,  DateTime firstOccurredAt,  DateTime lastOccurredAt,  bool read,  String body,  String? homeId,  Map<String, Object?> params,  String? deviceId,  String? entityId,  String? automationRuleId,  int occurrenceCount,  DateTime? resolvedAt,  String? resolvedNote,  DateTime? readAt)?  $default,) {final _that = this;
switch (_that) {
case _AppNotification() when $default != null:
return $default(_that.id,_that.category,_that.severity,_that.source,_that.type,_that.title,_that.firstOccurredAt,_that.lastOccurredAt,_that.read,_that.body,_that.homeId,_that.params,_that.deviceId,_that.entityId,_that.automationRuleId,_that.occurrenceCount,_that.resolvedAt,_that.resolvedNote,_that.readAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppNotification extends AppNotification {
  const _AppNotification({required this.id, @JsonKey(unknownEnumValue: NotificationCategory.unknown) required this.category, @JsonKey(unknownEnumValue: NotificationSeverity.unknown) required this.severity, required this.source, required this.type, required this.title, required this.firstOccurredAt, required this.lastOccurredAt, required this.read, this.body = '', this.homeId,  Map<String, Object?> params = const <String, Object?>{}, this.deviceId, this.entityId, this.automationRuleId, this.occurrenceCount = 1, this.resolvedAt, this.resolvedNote, this.readAt}): _params = params,super._();
  factory _AppNotification.fromJson(Map<String, dynamic> json) => _$AppNotificationFromJson(json);

@override final  String id;
@override@JsonKey(unknownEnumValue: NotificationCategory.unknown) final  NotificationCategory category;
@override@JsonKey(unknownEnumValue: NotificationSeverity.unknown) final  NotificationSeverity severity;
@override final  String source;
@override final  String type;
@override final  String title;
@override final  DateTime firstOccurredAt;
@override final  DateTime lastOccurredAt;
@override final  bool read;
@override@JsonKey() final  String body;
@override final  String? homeId;
 final  Map<String, Object?> _params;
@override@JsonKey() Map<String, Object?> get params {
  if (_params is EqualUnmodifiableMapView) return _params;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_params);
}

@override final  String? deviceId;
@override final  String? entityId;
@override final  String? automationRuleId;
@override@JsonKey() final  int occurrenceCount;
@override final  DateTime? resolvedAt;
@override final  String? resolvedNote;
@override final  DateTime? readAt;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppNotificationCopyWith<_AppNotification> get copyWith => __$AppNotificationCopyWithImpl<_AppNotification>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppNotificationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppNotification&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.source, source) || other.source == source)&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.firstOccurredAt, firstOccurredAt) || other.firstOccurredAt == firstOccurredAt)&&(identical(other.lastOccurredAt, lastOccurredAt) || other.lastOccurredAt == lastOccurredAt)&&(identical(other.read, read) || other.read == read)&&(identical(other.body, body) || other.body == body)&&(identical(other.homeId, homeId) || other.homeId == homeId)&&const DeepCollectionEquality().equals(other.params, _params)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.entityId, entityId) || other.entityId == entityId)&&(identical(other.automationRuleId, automationRuleId) || other.automationRuleId == automationRuleId)&&(identical(other.occurrenceCount, occurrenceCount) || other.occurrenceCount == occurrenceCount)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.resolvedNote, resolvedNote) || other.resolvedNote == resolvedNote)&&(identical(other.readAt, readAt) || other.readAt == readAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,category,severity,source,type,title,firstOccurredAt,lastOccurredAt,read,body,homeId,const DeepCollectionEquality().hash(_params),deviceId,entityId,automationRuleId,occurrenceCount,resolvedAt,resolvedNote,readAt]);
}

@override
String toString() {
    return 'AppNotification(id: $id, category: $category, severity: $severity, source: $source, type: $type, title: $title, firstOccurredAt: $firstOccurredAt, lastOccurredAt: $lastOccurredAt, read: $read, body: $body, homeId: $homeId, params: $params, deviceId: $deviceId, entityId: $entityId, automationRuleId: $automationRuleId, occurrenceCount: $occurrenceCount, resolvedAt: $resolvedAt, resolvedNote: $resolvedNote, readAt: $readAt)';
}


}

/// @nodoc
abstract mixin class _$AppNotificationCopyWith<$Res> implements $AppNotificationCopyWith<$Res> {
  factory _$AppNotificationCopyWith(_AppNotification value, $Res Function(_AppNotification) _then) = __$AppNotificationCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: NotificationCategory.unknown) NotificationCategory category,@JsonKey(unknownEnumValue: NotificationSeverity.unknown) NotificationSeverity severity, String source, String type, String title, DateTime firstOccurredAt, DateTime lastOccurredAt, bool read, String body, String? homeId, Map<String, Object?> params, String? deviceId, String? entityId, String? automationRuleId, int occurrenceCount, DateTime? resolvedAt, String? resolvedNote, DateTime? readAt
});




}
/// @nodoc
class __$AppNotificationCopyWithImpl<$Res>
    implements _$AppNotificationCopyWith<$Res> {
  __$AppNotificationCopyWithImpl(this._self, this._then);

  final _AppNotification _self;
  final $Res Function(_AppNotification) _then;

/// Create a copy of AppNotification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? severity = null,Object? source = null,Object? type = null,Object? title = null,Object? firstOccurredAt = null,Object? lastOccurredAt = null,Object? read = null,Object? body = null,Object? homeId = freezed,Object? params = null,Object? deviceId = freezed,Object? entityId = freezed,Object? automationRuleId = freezed,Object? occurrenceCount = null,Object? resolvedAt = freezed,Object? resolvedNote = freezed,Object? readAt = freezed,}) {
  return _then(_AppNotification(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NotificationCategory,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as NotificationSeverity,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,firstOccurredAt: null == firstOccurredAt ? _self.firstOccurredAt : firstOccurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastOccurredAt: null == lastOccurredAt ? _self.lastOccurredAt : lastOccurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,read: null == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,homeId: freezed == homeId ? _self.homeId : homeId // ignore: cast_nullable_to_non_nullable
as String?,params: null == params ? _self._params : params // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,deviceId: freezed == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,entityId: freezed == entityId ? _self.entityId : entityId // ignore: cast_nullable_to_non_nullable
as String?,automationRuleId: freezed == automationRuleId ? _self.automationRuleId : automationRuleId // ignore: cast_nullable_to_non_nullable
as String?,occurrenceCount: null == occurrenceCount ? _self.occurrenceCount : occurrenceCount // ignore: cast_nullable_to_non_nullable
as int,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resolvedNote: freezed == resolvedNote ? _self.resolvedNote : resolvedNote // ignore: cast_nullable_to_non_nullable
as String?,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$NotificationsPage {

 List<AppNotification> get items; String? get nextCursor;
/// Create a copy of NotificationsPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationsPageCopyWith<NotificationsPage> get copyWith => _$NotificationsPageCopyWithImpl<NotificationsPage>(this as NotificationsPage, _$identity);

  /// Serializes this NotificationsPage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationsPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationsPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationsPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextCursor);
}

@override
String toString() {
  final _this = this as NotificationsPage;
  return 'NotificationsPage(items: ${_this.items}, nextCursor: ${_this.nextCursor})';
}


}

/// @nodoc
abstract mixin class $NotificationsPageCopyWith<$Res>  {
  factory $NotificationsPageCopyWith(NotificationsPage value, $Res Function(NotificationsPage) _then) = _$NotificationsPageCopyWithImpl;
@useResult
$Res call({
 List<AppNotification> items, String? nextCursor
});




}
/// @nodoc
class _$NotificationsPageCopyWithImpl<$Res>
    implements $NotificationsPageCopyWith<$Res> {
  _$NotificationsPageCopyWithImpl(this._self, this._then);

  final NotificationsPage _self;
  final $Res Function(NotificationsPage) _then;

/// Create a copy of NotificationsPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(NotificationsPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationsPage].
extension NotificationsPagePatterns on NotificationsPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationsPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationsPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationsPage value)  $default,){
final _that = this;
switch (_that) {
case _NotificationsPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationsPage value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationsPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AppNotification> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationsPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AppNotification> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _NotificationsPage():
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AppNotification> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _NotificationsPage() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationsPage implements NotificationsPage {
  const _NotificationsPage({ List<AppNotification> items = const <AppNotification>[], this.nextCursor}): _items = items;
  factory _NotificationsPage.fromJson(Map<String, dynamic> json) => _$NotificationsPageFromJson(json);

 final  List<AppNotification> _items;
@override@JsonKey() List<AppNotification> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextCursor;

/// Create a copy of NotificationsPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationsPageCopyWith<_NotificationsPage> get copyWith => __$NotificationsPageCopyWithImpl<_NotificationsPage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationsPageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationsPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);
}

@override
String toString() {
    return 'NotificationsPage(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$NotificationsPageCopyWith<$Res> implements $NotificationsPageCopyWith<$Res> {
  factory _$NotificationsPageCopyWith(_NotificationsPage value, $Res Function(_NotificationsPage) _then) = __$NotificationsPageCopyWithImpl;
@override @useResult
$Res call({
 List<AppNotification> items, String? nextCursor
});




}
/// @nodoc
class __$NotificationsPageCopyWithImpl<$Res>
    implements _$NotificationsPageCopyWith<$Res> {
  __$NotificationsPageCopyWithImpl(this._self, this._then);

  final _NotificationsPage _self;
  final $Res Function(_NotificationsPage) _then;

/// Create a copy of NotificationsPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_NotificationsPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<AppNotification>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$UnreadNotificationsCount {

 int get unread; int get unreadCritical; int get unresolvedUnread;
/// Create a copy of UnreadNotificationsCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnreadNotificationsCountCopyWith<UnreadNotificationsCount> get copyWith => _$UnreadNotificationsCountCopyWithImpl<UnreadNotificationsCount>(this as UnreadNotificationsCount, _$identity);

  /// Serializes this UnreadNotificationsCount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UnreadNotificationsCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnreadNotificationsCount&&(identical(other.unread, _this.unread) || other.unread == _this.unread)&&(identical(other.unreadCritical, _this.unreadCritical) || other.unreadCritical == _this.unreadCritical)&&(identical(other.unresolvedUnread, _this.unresolvedUnread) || other.unresolvedUnread == _this.unresolvedUnread));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UnreadNotificationsCount;
  return Object.hash(runtimeType,_this.unread,_this.unreadCritical,_this.unresolvedUnread);
}

@override
String toString() {
  final _this = this as UnreadNotificationsCount;
  return 'UnreadNotificationsCount(unread: ${_this.unread}, unreadCritical: ${_this.unreadCritical}, unresolvedUnread: ${_this.unresolvedUnread})';
}


}

/// @nodoc
abstract mixin class $UnreadNotificationsCountCopyWith<$Res>  {
  factory $UnreadNotificationsCountCopyWith(UnreadNotificationsCount value, $Res Function(UnreadNotificationsCount) _then) = _$UnreadNotificationsCountCopyWithImpl;
@useResult
$Res call({
 int unread, int unreadCritical, int unresolvedUnread
});




}
/// @nodoc
class _$UnreadNotificationsCountCopyWithImpl<$Res>
    implements $UnreadNotificationsCountCopyWith<$Res> {
  _$UnreadNotificationsCountCopyWithImpl(this._self, this._then);

  final UnreadNotificationsCount _self;
  final $Res Function(UnreadNotificationsCount) _then;

/// Create a copy of UnreadNotificationsCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unread = null,Object? unreadCritical = null,Object? unresolvedUnread = null,}) {
  return _then(UnreadNotificationsCount(
unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as int,unreadCritical: null == unreadCritical ? _self.unreadCritical : unreadCritical // ignore: cast_nullable_to_non_nullable
as int,unresolvedUnread: null == unresolvedUnread ? _self.unresolvedUnread : unresolvedUnread // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [UnreadNotificationsCount].
extension UnreadNotificationsCountPatterns on UnreadNotificationsCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UnreadNotificationsCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UnreadNotificationsCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UnreadNotificationsCount value)  $default,){
final _that = this;
switch (_that) {
case _UnreadNotificationsCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UnreadNotificationsCount value)?  $default,){
final _that = this;
switch (_that) {
case _UnreadNotificationsCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int unread,  int unreadCritical,  int unresolvedUnread)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UnreadNotificationsCount() when $default != null:
return $default(_that.unread,_that.unreadCritical,_that.unresolvedUnread);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int unread,  int unreadCritical,  int unresolvedUnread)  $default,) {final _that = this;
switch (_that) {
case _UnreadNotificationsCount():
return $default(_that.unread,_that.unreadCritical,_that.unresolvedUnread);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int unread,  int unreadCritical,  int unresolvedUnread)?  $default,) {final _that = this;
switch (_that) {
case _UnreadNotificationsCount() when $default != null:
return $default(_that.unread,_that.unreadCritical,_that.unresolvedUnread);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UnreadNotificationsCount implements UnreadNotificationsCount {
  const _UnreadNotificationsCount({required this.unread, required this.unreadCritical, required this.unresolvedUnread});
  factory _UnreadNotificationsCount.fromJson(Map<String, dynamic> json) => _$UnreadNotificationsCountFromJson(json);

@override final  int unread;
@override final  int unreadCritical;
@override final  int unresolvedUnread;

/// Create a copy of UnreadNotificationsCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnreadNotificationsCountCopyWith<_UnreadNotificationsCount> get copyWith => __$UnreadNotificationsCountCopyWithImpl<_UnreadNotificationsCount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnreadNotificationsCountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnreadNotificationsCount&&(identical(other.unread, unread) || other.unread == unread)&&(identical(other.unreadCritical, unreadCritical) || other.unreadCritical == unreadCritical)&&(identical(other.unresolvedUnread, unresolvedUnread) || other.unresolvedUnread == unresolvedUnread));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,unread,unreadCritical,unresolvedUnread);
}

@override
String toString() {
    return 'UnreadNotificationsCount(unread: $unread, unreadCritical: $unreadCritical, unresolvedUnread: $unresolvedUnread)';
}


}

/// @nodoc
abstract mixin class _$UnreadNotificationsCountCopyWith<$Res> implements $UnreadNotificationsCountCopyWith<$Res> {
  factory _$UnreadNotificationsCountCopyWith(_UnreadNotificationsCount value, $Res Function(_UnreadNotificationsCount) _then) = __$UnreadNotificationsCountCopyWithImpl;
@override @useResult
$Res call({
 int unread, int unreadCritical, int unresolvedUnread
});




}
/// @nodoc
class __$UnreadNotificationsCountCopyWithImpl<$Res>
    implements _$UnreadNotificationsCountCopyWith<$Res> {
  __$UnreadNotificationsCountCopyWithImpl(this._self, this._then);

  final _UnreadNotificationsCount _self;
  final $Res Function(_UnreadNotificationsCount) _then;

/// Create a copy of UnreadNotificationsCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unread = null,Object? unreadCritical = null,Object? unresolvedUnread = null,}) {
  return _then(_UnreadNotificationsCount(
unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as int,unreadCritical: null == unreadCritical ? _self.unreadCritical : unreadCritical // ignore: cast_nullable_to_non_nullable
as int,unresolvedUnread: null == unresolvedUnread ? _self.unresolvedUnread : unresolvedUnread // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MarkAllReadResult {

 int get updated;
/// Create a copy of MarkAllReadResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkAllReadResultCopyWith<MarkAllReadResult> get copyWith => _$MarkAllReadResultCopyWithImpl<MarkAllReadResult>(this as MarkAllReadResult, _$identity);

  /// Serializes this MarkAllReadResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MarkAllReadResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkAllReadResult&&(identical(other.updated, _this.updated) || other.updated == _this.updated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MarkAllReadResult;
  return Object.hash(runtimeType,_this.updated);
}

@override
String toString() {
  final _this = this as MarkAllReadResult;
  return 'MarkAllReadResult(updated: ${_this.updated})';
}


}

/// @nodoc
abstract mixin class $MarkAllReadResultCopyWith<$Res>  {
  factory $MarkAllReadResultCopyWith(MarkAllReadResult value, $Res Function(MarkAllReadResult) _then) = _$MarkAllReadResultCopyWithImpl;
@useResult
$Res call({
 int updated
});




}
/// @nodoc
class _$MarkAllReadResultCopyWithImpl<$Res>
    implements $MarkAllReadResultCopyWith<$Res> {
  _$MarkAllReadResultCopyWithImpl(this._self, this._then);

  final MarkAllReadResult _self;
  final $Res Function(MarkAllReadResult) _then;

/// Create a copy of MarkAllReadResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? updated = null,}) {
  return _then(MarkAllReadResult(
updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MarkAllReadResult].
extension MarkAllReadResultPatterns on MarkAllReadResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MarkAllReadResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MarkAllReadResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MarkAllReadResult value)  $default,){
final _that = this;
switch (_that) {
case _MarkAllReadResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MarkAllReadResult value)?  $default,){
final _that = this;
switch (_that) {
case _MarkAllReadResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int updated)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MarkAllReadResult() when $default != null:
return $default(_that.updated);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int updated)  $default,) {final _that = this;
switch (_that) {
case _MarkAllReadResult():
return $default(_that.updated);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int updated)?  $default,) {final _that = this;
switch (_that) {
case _MarkAllReadResult() when $default != null:
return $default(_that.updated);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MarkAllReadResult implements MarkAllReadResult {
  const _MarkAllReadResult({required this.updated});
  factory _MarkAllReadResult.fromJson(Map<String, dynamic> json) => _$MarkAllReadResultFromJson(json);

@override final  int updated;

/// Create a copy of MarkAllReadResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarkAllReadResultCopyWith<_MarkAllReadResult> get copyWith => __$MarkAllReadResultCopyWithImpl<_MarkAllReadResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MarkAllReadResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarkAllReadResult&&(identical(other.updated, updated) || other.updated == updated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,updated);
}

@override
String toString() {
    return 'MarkAllReadResult(updated: $updated)';
}


}

/// @nodoc
abstract mixin class _$MarkAllReadResultCopyWith<$Res> implements $MarkAllReadResultCopyWith<$Res> {
  factory _$MarkAllReadResultCopyWith(_MarkAllReadResult value, $Res Function(_MarkAllReadResult) _then) = __$MarkAllReadResultCopyWithImpl;
@override @useResult
$Res call({
 int updated
});




}
/// @nodoc
class __$MarkAllReadResultCopyWithImpl<$Res>
    implements _$MarkAllReadResultCopyWith<$Res> {
  __$MarkAllReadResultCopyWithImpl(this._self, this._then);

  final _MarkAllReadResult _self;
  final $Res Function(_MarkAllReadResult) _then;

/// Create a copy of MarkAllReadResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? updated = null,}) {
  return _then(_MarkAllReadResult(
updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$NotificationPreference {

@JsonKey(unknownEnumValue: NotificationCategory.unknown) NotificationCategory get category; bool get inAppEnabled; bool get pushEnabled;@JsonKey(unknownEnumValue: NotificationSeverity.unknown) NotificationSeverity get minSeverity; int? get quietStartMin; int? get quietEndMin; int get utcOffsetMin;
/// Create a copy of NotificationPreference
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPreferenceCopyWith<NotificationPreference> get copyWith => _$NotificationPreferenceCopyWithImpl<NotificationPreference>(this as NotificationPreference, _$identity);

  /// Serializes this NotificationPreference to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationPreference;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPreference&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.inAppEnabled, _this.inAppEnabled) || other.inAppEnabled == _this.inAppEnabled)&&(identical(other.pushEnabled, _this.pushEnabled) || other.pushEnabled == _this.pushEnabled)&&(identical(other.minSeverity, _this.minSeverity) || other.minSeverity == _this.minSeverity)&&(identical(other.quietStartMin, _this.quietStartMin) || other.quietStartMin == _this.quietStartMin)&&(identical(other.quietEndMin, _this.quietEndMin) || other.quietEndMin == _this.quietEndMin)&&(identical(other.utcOffsetMin, _this.utcOffsetMin) || other.utcOffsetMin == _this.utcOffsetMin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationPreference;
  return Object.hash(runtimeType,_this.category,_this.inAppEnabled,_this.pushEnabled,_this.minSeverity,_this.quietStartMin,_this.quietEndMin,_this.utcOffsetMin);
}

@override
String toString() {
  final _this = this as NotificationPreference;
  return 'NotificationPreference(category: ${_this.category}, inAppEnabled: ${_this.inAppEnabled}, pushEnabled: ${_this.pushEnabled}, minSeverity: ${_this.minSeverity}, quietStartMin: ${_this.quietStartMin}, quietEndMin: ${_this.quietEndMin}, utcOffsetMin: ${_this.utcOffsetMin})';
}


}

/// @nodoc
abstract mixin class $NotificationPreferenceCopyWith<$Res>  {
  factory $NotificationPreferenceCopyWith(NotificationPreference value, $Res Function(NotificationPreference) _then) = _$NotificationPreferenceCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: NotificationCategory.unknown) NotificationCategory category, bool inAppEnabled, bool pushEnabled,@JsonKey(unknownEnumValue: NotificationSeverity.unknown) NotificationSeverity minSeverity, int? quietStartMin, int? quietEndMin, int utcOffsetMin
});




}
/// @nodoc
class _$NotificationPreferenceCopyWithImpl<$Res>
    implements $NotificationPreferenceCopyWith<$Res> {
  _$NotificationPreferenceCopyWithImpl(this._self, this._then);

  final NotificationPreference _self;
  final $Res Function(NotificationPreference) _then;

/// Create a copy of NotificationPreference
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = null,Object? inAppEnabled = null,Object? pushEnabled = null,Object? minSeverity = null,Object? quietStartMin = freezed,Object? quietEndMin = freezed,Object? utcOffsetMin = null,}) {
  return _then(NotificationPreference(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NotificationCategory,inAppEnabled: null == inAppEnabled ? _self.inAppEnabled : inAppEnabled // ignore: cast_nullable_to_non_nullable
as bool,pushEnabled: null == pushEnabled ? _self.pushEnabled : pushEnabled // ignore: cast_nullable_to_non_nullable
as bool,minSeverity: null == minSeverity ? _self.minSeverity : minSeverity // ignore: cast_nullable_to_non_nullable
as NotificationSeverity,quietStartMin: freezed == quietStartMin ? _self.quietStartMin : quietStartMin // ignore: cast_nullable_to_non_nullable
as int?,quietEndMin: freezed == quietEndMin ? _self.quietEndMin : quietEndMin // ignore: cast_nullable_to_non_nullable
as int?,utcOffsetMin: null == utcOffsetMin ? _self.utcOffsetMin : utcOffsetMin // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationPreference].
extension NotificationPreferencePatterns on NotificationPreference {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationPreference value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationPreference() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationPreference value)  $default,){
final _that = this;
switch (_that) {
case _NotificationPreference():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationPreference value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationPreference() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: NotificationCategory.unknown)  NotificationCategory category,  bool inAppEnabled,  bool pushEnabled, @JsonKey(unknownEnumValue: NotificationSeverity.unknown)  NotificationSeverity minSeverity,  int? quietStartMin,  int? quietEndMin,  int utcOffsetMin)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationPreference() when $default != null:
return $default(_that.category,_that.inAppEnabled,_that.pushEnabled,_that.minSeverity,_that.quietStartMin,_that.quietEndMin,_that.utcOffsetMin);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: NotificationCategory.unknown)  NotificationCategory category,  bool inAppEnabled,  bool pushEnabled, @JsonKey(unknownEnumValue: NotificationSeverity.unknown)  NotificationSeverity minSeverity,  int? quietStartMin,  int? quietEndMin,  int utcOffsetMin)  $default,) {final _that = this;
switch (_that) {
case _NotificationPreference():
return $default(_that.category,_that.inAppEnabled,_that.pushEnabled,_that.minSeverity,_that.quietStartMin,_that.quietEndMin,_that.utcOffsetMin);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: NotificationCategory.unknown)  NotificationCategory category,  bool inAppEnabled,  bool pushEnabled, @JsonKey(unknownEnumValue: NotificationSeverity.unknown)  NotificationSeverity minSeverity,  int? quietStartMin,  int? quietEndMin,  int utcOffsetMin)?  $default,) {final _that = this;
switch (_that) {
case _NotificationPreference() when $default != null:
return $default(_that.category,_that.inAppEnabled,_that.pushEnabled,_that.minSeverity,_that.quietStartMin,_that.quietEndMin,_that.utcOffsetMin);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationPreference implements NotificationPreference {
  const _NotificationPreference({@JsonKey(unknownEnumValue: NotificationCategory.unknown) required this.category, required this.inAppEnabled, required this.pushEnabled, @JsonKey(unknownEnumValue: NotificationSeverity.unknown) required this.minSeverity, this.quietStartMin, this.quietEndMin, this.utcOffsetMin = 0});
  factory _NotificationPreference.fromJson(Map<String, dynamic> json) => _$NotificationPreferenceFromJson(json);

@override@JsonKey(unknownEnumValue: NotificationCategory.unknown) final  NotificationCategory category;
@override final  bool inAppEnabled;
@override final  bool pushEnabled;
@override@JsonKey(unknownEnumValue: NotificationSeverity.unknown) final  NotificationSeverity minSeverity;
@override final  int? quietStartMin;
@override final  int? quietEndMin;
@override@JsonKey() final  int utcOffsetMin;

/// Create a copy of NotificationPreference
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationPreferenceCopyWith<_NotificationPreference> get copyWith => __$NotificationPreferenceCopyWithImpl<_NotificationPreference>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationPreferenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationPreference&&(identical(other.category, category) || other.category == category)&&(identical(other.inAppEnabled, inAppEnabled) || other.inAppEnabled == inAppEnabled)&&(identical(other.pushEnabled, pushEnabled) || other.pushEnabled == pushEnabled)&&(identical(other.minSeverity, minSeverity) || other.minSeverity == minSeverity)&&(identical(other.quietStartMin, quietStartMin) || other.quietStartMin == quietStartMin)&&(identical(other.quietEndMin, quietEndMin) || other.quietEndMin == quietEndMin)&&(identical(other.utcOffsetMin, utcOffsetMin) || other.utcOffsetMin == utcOffsetMin));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,category,inAppEnabled,pushEnabled,minSeverity,quietStartMin,quietEndMin,utcOffsetMin);
}

@override
String toString() {
    return 'NotificationPreference(category: $category, inAppEnabled: $inAppEnabled, pushEnabled: $pushEnabled, minSeverity: $minSeverity, quietStartMin: $quietStartMin, quietEndMin: $quietEndMin, utcOffsetMin: $utcOffsetMin)';
}


}

/// @nodoc
abstract mixin class _$NotificationPreferenceCopyWith<$Res> implements $NotificationPreferenceCopyWith<$Res> {
  factory _$NotificationPreferenceCopyWith(_NotificationPreference value, $Res Function(_NotificationPreference) _then) = __$NotificationPreferenceCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: NotificationCategory.unknown) NotificationCategory category, bool inAppEnabled, bool pushEnabled,@JsonKey(unknownEnumValue: NotificationSeverity.unknown) NotificationSeverity minSeverity, int? quietStartMin, int? quietEndMin, int utcOffsetMin
});




}
/// @nodoc
class __$NotificationPreferenceCopyWithImpl<$Res>
    implements _$NotificationPreferenceCopyWith<$Res> {
  __$NotificationPreferenceCopyWithImpl(this._self, this._then);

  final _NotificationPreference _self;
  final $Res Function(_NotificationPreference) _then;

/// Create a copy of NotificationPreference
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = null,Object? inAppEnabled = null,Object? pushEnabled = null,Object? minSeverity = null,Object? quietStartMin = freezed,Object? quietEndMin = freezed,Object? utcOffsetMin = null,}) {
  return _then(_NotificationPreference(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NotificationCategory,inAppEnabled: null == inAppEnabled ? _self.inAppEnabled : inAppEnabled // ignore: cast_nullable_to_non_nullable
as bool,pushEnabled: null == pushEnabled ? _self.pushEnabled : pushEnabled // ignore: cast_nullable_to_non_nullable
as bool,minSeverity: null == minSeverity ? _self.minSeverity : minSeverity // ignore: cast_nullable_to_non_nullable
as NotificationSeverity,quietStartMin: freezed == quietStartMin ? _self.quietStartMin : quietStartMin // ignore: cast_nullable_to_non_nullable
as int?,quietEndMin: freezed == quietEndMin ? _self.quietEndMin : quietEndMin // ignore: cast_nullable_to_non_nullable
as int?,utcOffsetMin: null == utcOffsetMin ? _self.utcOffsetMin : utcOffsetMin // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$NotificationOverride {

@JsonKey(unknownEnumValue: NotificationOverrideScope.unknown) NotificationOverrideScope get scopeType; String get scopeId; String get category; bool? get inAppEnabled; bool? get pushEnabled;@JsonKey(unknownEnumValue: NotificationSeverity.unknown) NotificationSeverity? get minSeverity;
/// Create a copy of NotificationOverride
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationOverrideCopyWith<NotificationOverride> get copyWith => _$NotificationOverrideCopyWithImpl<NotificationOverride>(this as NotificationOverride, _$identity);

  /// Serializes this NotificationOverride to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationOverride;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationOverride&&(identical(other.scopeType, _this.scopeType) || other.scopeType == _this.scopeType)&&(identical(other.scopeId, _this.scopeId) || other.scopeId == _this.scopeId)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.inAppEnabled, _this.inAppEnabled) || other.inAppEnabled == _this.inAppEnabled)&&(identical(other.pushEnabled, _this.pushEnabled) || other.pushEnabled == _this.pushEnabled)&&(identical(other.minSeverity, _this.minSeverity) || other.minSeverity == _this.minSeverity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationOverride;
  return Object.hash(runtimeType,_this.scopeType,_this.scopeId,_this.category,_this.inAppEnabled,_this.pushEnabled,_this.minSeverity);
}

@override
String toString() {
  final _this = this as NotificationOverride;
  return 'NotificationOverride(scopeType: ${_this.scopeType}, scopeId: ${_this.scopeId}, category: ${_this.category}, inAppEnabled: ${_this.inAppEnabled}, pushEnabled: ${_this.pushEnabled}, minSeverity: ${_this.minSeverity})';
}


}

/// @nodoc
abstract mixin class $NotificationOverrideCopyWith<$Res>  {
  factory $NotificationOverrideCopyWith(NotificationOverride value, $Res Function(NotificationOverride) _then) = _$NotificationOverrideCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: NotificationOverrideScope.unknown) NotificationOverrideScope scopeType, String scopeId, String category, bool? inAppEnabled, bool? pushEnabled,@JsonKey(unknownEnumValue: NotificationSeverity.unknown) NotificationSeverity? minSeverity
});




}
/// @nodoc
class _$NotificationOverrideCopyWithImpl<$Res>
    implements $NotificationOverrideCopyWith<$Res> {
  _$NotificationOverrideCopyWithImpl(this._self, this._then);

  final NotificationOverride _self;
  final $Res Function(NotificationOverride) _then;

/// Create a copy of NotificationOverride
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scopeType = null,Object? scopeId = null,Object? category = null,Object? inAppEnabled = freezed,Object? pushEnabled = freezed,Object? minSeverity = freezed,}) {
  return _then(NotificationOverride(
scopeType: null == scopeType ? _self.scopeType : scopeType // ignore: cast_nullable_to_non_nullable
as NotificationOverrideScope,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,inAppEnabled: freezed == inAppEnabled ? _self.inAppEnabled : inAppEnabled // ignore: cast_nullable_to_non_nullable
as bool?,pushEnabled: freezed == pushEnabled ? _self.pushEnabled : pushEnabled // ignore: cast_nullable_to_non_nullable
as bool?,minSeverity: freezed == minSeverity ? _self.minSeverity : minSeverity // ignore: cast_nullable_to_non_nullable
as NotificationSeverity?,
  ));
}

}


/// Adds pattern-matching-related methods to [NotificationOverride].
extension NotificationOverridePatterns on NotificationOverride {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationOverride value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationOverride() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationOverride value)  $default,){
final _that = this;
switch (_that) {
case _NotificationOverride():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationOverride value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationOverride() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: NotificationOverrideScope.unknown)  NotificationOverrideScope scopeType,  String scopeId,  String category,  bool? inAppEnabled,  bool? pushEnabled, @JsonKey(unknownEnumValue: NotificationSeverity.unknown)  NotificationSeverity? minSeverity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationOverride() when $default != null:
return $default(_that.scopeType,_that.scopeId,_that.category,_that.inAppEnabled,_that.pushEnabled,_that.minSeverity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: NotificationOverrideScope.unknown)  NotificationOverrideScope scopeType,  String scopeId,  String category,  bool? inAppEnabled,  bool? pushEnabled, @JsonKey(unknownEnumValue: NotificationSeverity.unknown)  NotificationSeverity? minSeverity)  $default,) {final _that = this;
switch (_that) {
case _NotificationOverride():
return $default(_that.scopeType,_that.scopeId,_that.category,_that.inAppEnabled,_that.pushEnabled,_that.minSeverity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: NotificationOverrideScope.unknown)  NotificationOverrideScope scopeType,  String scopeId,  String category,  bool? inAppEnabled,  bool? pushEnabled, @JsonKey(unknownEnumValue: NotificationSeverity.unknown)  NotificationSeverity? minSeverity)?  $default,) {final _that = this;
switch (_that) {
case _NotificationOverride() when $default != null:
return $default(_that.scopeType,_that.scopeId,_that.category,_that.inAppEnabled,_that.pushEnabled,_that.minSeverity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationOverride implements NotificationOverride {
  const _NotificationOverride({@JsonKey(unknownEnumValue: NotificationOverrideScope.unknown) required this.scopeType, required this.scopeId, required this.category, this.inAppEnabled, this.pushEnabled, @JsonKey(unknownEnumValue: NotificationSeverity.unknown) this.minSeverity});
  factory _NotificationOverride.fromJson(Map<String, dynamic> json) => _$NotificationOverrideFromJson(json);

@override@JsonKey(unknownEnumValue: NotificationOverrideScope.unknown) final  NotificationOverrideScope scopeType;
@override final  String scopeId;
@override final  String category;
@override final  bool? inAppEnabled;
@override final  bool? pushEnabled;
@override@JsonKey(unknownEnumValue: NotificationSeverity.unknown) final  NotificationSeverity? minSeverity;

/// Create a copy of NotificationOverride
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationOverrideCopyWith<_NotificationOverride> get copyWith => __$NotificationOverrideCopyWithImpl<_NotificationOverride>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationOverrideToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationOverride&&(identical(other.scopeType, scopeType) || other.scopeType == scopeType)&&(identical(other.scopeId, scopeId) || other.scopeId == scopeId)&&(identical(other.category, category) || other.category == category)&&(identical(other.inAppEnabled, inAppEnabled) || other.inAppEnabled == inAppEnabled)&&(identical(other.pushEnabled, pushEnabled) || other.pushEnabled == pushEnabled)&&(identical(other.minSeverity, minSeverity) || other.minSeverity == minSeverity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scopeType,scopeId,category,inAppEnabled,pushEnabled,minSeverity);
}

@override
String toString() {
    return 'NotificationOverride(scopeType: $scopeType, scopeId: $scopeId, category: $category, inAppEnabled: $inAppEnabled, pushEnabled: $pushEnabled, minSeverity: $minSeverity)';
}


}

/// @nodoc
abstract mixin class _$NotificationOverrideCopyWith<$Res> implements $NotificationOverrideCopyWith<$Res> {
  factory _$NotificationOverrideCopyWith(_NotificationOverride value, $Res Function(_NotificationOverride) _then) = __$NotificationOverrideCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: NotificationOverrideScope.unknown) NotificationOverrideScope scopeType, String scopeId, String category, bool? inAppEnabled, bool? pushEnabled,@JsonKey(unknownEnumValue: NotificationSeverity.unknown) NotificationSeverity? minSeverity
});




}
/// @nodoc
class __$NotificationOverrideCopyWithImpl<$Res>
    implements _$NotificationOverrideCopyWith<$Res> {
  __$NotificationOverrideCopyWithImpl(this._self, this._then);

  final _NotificationOverride _self;
  final $Res Function(_NotificationOverride) _then;

/// Create a copy of NotificationOverride
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scopeType = null,Object? scopeId = null,Object? category = null,Object? inAppEnabled = freezed,Object? pushEnabled = freezed,Object? minSeverity = freezed,}) {
  return _then(_NotificationOverride(
scopeType: null == scopeType ? _self.scopeType : scopeType // ignore: cast_nullable_to_non_nullable
as NotificationOverrideScope,scopeId: null == scopeId ? _self.scopeId : scopeId // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,inAppEnabled: freezed == inAppEnabled ? _self.inAppEnabled : inAppEnabled // ignore: cast_nullable_to_non_nullable
as bool?,pushEnabled: freezed == pushEnabled ? _self.pushEnabled : pushEnabled // ignore: cast_nullable_to_non_nullable
as bool?,minSeverity: freezed == minSeverity ? _self.minSeverity : minSeverity // ignore: cast_nullable_to_non_nullable
as NotificationSeverity?,
  ));
}


}

// dart format on
