// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'life_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LifeEventDetails {

 LifeEventType get type;/// When it happened, or started.
 ZonedTimestamp get startAt;/// `null` for meals and caffeine, and while a focus session runs. Sleep
/// starts at bedtime and ends at wake time.
 ZonedTimestamp? get endAt;/// One of `lifeEventChoices[type]`; `null` for focus and sleep.
 String? get choice;/// Caffeine only; `null` when left out.
 String? get amount; String? get note;/// A deletion is a version too, so it synchronizes and can be undone.
 bool get deleted;
/// Create a copy of LifeEventDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeEventDetailsCopyWith<LifeEventDetails> get copyWith => _$LifeEventDetailsCopyWithImpl<LifeEventDetails>(this as LifeEventDetails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LifeEventDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeEventDetails&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt)&&(identical(other.choice, _this.choice) || other.choice == _this.choice)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted));
}


@override
int get hashCode {
  final _this = this as LifeEventDetails;
  return Object.hash(runtimeType,_this.type,_this.startAt,_this.endAt,_this.choice,_this.amount,_this.note,_this.deleted);
}

@override
String toString() {
  final _this = this as LifeEventDetails;
  return 'LifeEventDetails(type: ${_this.type}, startAt: ${_this.startAt}, endAt: ${_this.endAt}, choice: ${_this.choice}, amount: ${_this.amount}, note: ${_this.note}, deleted: ${_this.deleted})';
}


}

/// @nodoc
abstract mixin class $LifeEventDetailsCopyWith<$Res>  {
  factory $LifeEventDetailsCopyWith(LifeEventDetails value, $Res Function(LifeEventDetails) _then) = _$LifeEventDetailsCopyWithImpl;
@useResult
$Res call({
 LifeEventType type, ZonedTimestamp startAt, ZonedTimestamp? endAt, String? choice, String? amount, String? note, bool deleted
});


$ZonedTimestampCopyWith<$Res> get startAt;$ZonedTimestampCopyWith<$Res>? get endAt;

}
/// @nodoc
class _$LifeEventDetailsCopyWithImpl<$Res>
    implements $LifeEventDetailsCopyWith<$Res> {
  _$LifeEventDetailsCopyWithImpl(this._self, this._then);

  final LifeEventDetails _self;
  final $Res Function(LifeEventDetails) _then;

/// Create a copy of LifeEventDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? startAt = null,Object? endAt = freezed,Object? choice = freezed,Object? amount = freezed,Object? note = freezed,Object? deleted = null,}) {
  return _then(LifeEventDetails(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LifeEventType,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as ZonedTimestamp,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as ZonedTimestamp?,choice: freezed == choice ? _self.choice : choice // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of LifeEventDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ZonedTimestampCopyWith<$Res> get startAt {
  
  return $ZonedTimestampCopyWith<$Res>(_self.startAt, (value) {
    return _then(_self.copyWith(startAt: value));
  });
}/// Create a copy of LifeEventDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ZonedTimestampCopyWith<$Res>? get endAt {
    if (_self.endAt == null) {
    return null;
  }

  return $ZonedTimestampCopyWith<$Res>(_self.endAt!, (value) {
    return _then(_self.copyWith(endAt: value));
  });
}
}


/// Adds pattern-matching-related methods to [LifeEventDetails].
extension LifeEventDetailsPatterns on LifeEventDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeEventDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeEventDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeEventDetails value)  $default,){
final _that = this;
switch (_that) {
case _LifeEventDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeEventDetails value)?  $default,){
final _that = this;
switch (_that) {
case _LifeEventDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LifeEventType type,  ZonedTimestamp startAt,  ZonedTimestamp? endAt,  String? choice,  String? amount,  String? note,  bool deleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeEventDetails() when $default != null:
return $default(_that.type,_that.startAt,_that.endAt,_that.choice,_that.amount,_that.note,_that.deleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LifeEventType type,  ZonedTimestamp startAt,  ZonedTimestamp? endAt,  String? choice,  String? amount,  String? note,  bool deleted)  $default,) {final _that = this;
switch (_that) {
case _LifeEventDetails():
return $default(_that.type,_that.startAt,_that.endAt,_that.choice,_that.amount,_that.note,_that.deleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LifeEventType type,  ZonedTimestamp startAt,  ZonedTimestamp? endAt,  String? choice,  String? amount,  String? note,  bool deleted)?  $default,) {final _that = this;
switch (_that) {
case _LifeEventDetails() when $default != null:
return $default(_that.type,_that.startAt,_that.endAt,_that.choice,_that.amount,_that.note,_that.deleted);case _:
  return null;

}
}

}

/// @nodoc


class _LifeEventDetails extends LifeEventDetails {
  const _LifeEventDetails({required this.type, required this.startAt, this.endAt, this.choice, this.amount, this.note, this.deleted = false}): super._();
  

@override final  LifeEventType type;
/// When it happened, or started.
@override final  ZonedTimestamp startAt;
/// `null` for meals and caffeine, and while a focus session runs. Sleep
/// starts at bedtime and ends at wake time.
@override final  ZonedTimestamp? endAt;
/// One of `lifeEventChoices[type]`; `null` for focus and sleep.
@override final  String? choice;
/// Caffeine only; `null` when left out.
@override final  String? amount;
@override final  String? note;
/// A deletion is a version too, so it synchronizes and can be undone.
@override@JsonKey() final  bool deleted;

/// Create a copy of LifeEventDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeEventDetailsCopyWith<_LifeEventDetails> get copyWith => __$LifeEventDetailsCopyWithImpl<_LifeEventDetails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeEventDetails&&(identical(other.type, type) || other.type == type)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.choice, choice) || other.choice == choice)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.note, note) || other.note == note)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,startAt,endAt,choice,amount,note,deleted);
}

@override
String toString() {
    return 'LifeEventDetails(type: $type, startAt: $startAt, endAt: $endAt, choice: $choice, amount: $amount, note: $note, deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class _$LifeEventDetailsCopyWith<$Res> implements $LifeEventDetailsCopyWith<$Res> {
  factory _$LifeEventDetailsCopyWith(_LifeEventDetails value, $Res Function(_LifeEventDetails) _then) = __$LifeEventDetailsCopyWithImpl;
@override @useResult
$Res call({
 LifeEventType type, ZonedTimestamp startAt, ZonedTimestamp? endAt, String? choice, String? amount, String? note, bool deleted
});


@override $ZonedTimestampCopyWith<$Res> get startAt;@override $ZonedTimestampCopyWith<$Res>? get endAt;

}
/// @nodoc
class __$LifeEventDetailsCopyWithImpl<$Res>
    implements _$LifeEventDetailsCopyWith<$Res> {
  __$LifeEventDetailsCopyWithImpl(this._self, this._then);

  final _LifeEventDetails _self;
  final $Res Function(_LifeEventDetails) _then;

/// Create a copy of LifeEventDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? startAt = null,Object? endAt = freezed,Object? choice = freezed,Object? amount = freezed,Object? note = freezed,Object? deleted = null,}) {
  return _then(_LifeEventDetails(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LifeEventType,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as ZonedTimestamp,endAt: freezed == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as ZonedTimestamp?,choice: freezed == choice ? _self.choice : choice // ignore: cast_nullable_to_non_nullable
as String?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of LifeEventDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ZonedTimestampCopyWith<$Res> get startAt {
  
  return $ZonedTimestampCopyWith<$Res>(_self.startAt, (value) {
    return _then(_self.copyWith(startAt: value));
  });
}/// Create a copy of LifeEventDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ZonedTimestampCopyWith<$Res>? get endAt {
    if (_self.endAt == null) {
    return null;
  }

  return $ZonedTimestampCopyWith<$Res>(_self.endAt!, (value) {
    return _then(_self.copyWith(endAt: value));
  });
}
}

/// @nodoc
mixin _$LifeEvent {

 String get id;/// 1 when created, plus one for each saved change.
 int get version; LifeEventDetails get details;/// The highest version the server confirmed; `null` until the first.
 int? get syncedVersion;
/// Create a copy of LifeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeEventCopyWith<LifeEvent> get copyWith => _$LifeEventCopyWithImpl<LifeEvent>(this as LifeEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LifeEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.syncedVersion, _this.syncedVersion) || other.syncedVersion == _this.syncedVersion));
}


@override
int get hashCode {
  final _this = this as LifeEvent;
  return Object.hash(runtimeType,_this.id,_this.version,_this.details,_this.syncedVersion);
}

@override
String toString() {
  final _this = this as LifeEvent;
  return 'LifeEvent(id: ${_this.id}, version: ${_this.version}, details: ${_this.details}, syncedVersion: ${_this.syncedVersion})';
}


}

/// @nodoc
abstract mixin class $LifeEventCopyWith<$Res>  {
  factory $LifeEventCopyWith(LifeEvent value, $Res Function(LifeEvent) _then) = _$LifeEventCopyWithImpl;
@useResult
$Res call({
 String id, int version, LifeEventDetails details, int? syncedVersion
});


$LifeEventDetailsCopyWith<$Res> get details;

}
/// @nodoc
class _$LifeEventCopyWithImpl<$Res>
    implements $LifeEventCopyWith<$Res> {
  _$LifeEventCopyWithImpl(this._self, this._then);

  final LifeEvent _self;
  final $Res Function(LifeEvent) _then;

/// Create a copy of LifeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? version = null,Object? details = null,Object? syncedVersion = freezed,}) {
  return _then(LifeEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as LifeEventDetails,syncedVersion: freezed == syncedVersion ? _self.syncedVersion : syncedVersion // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of LifeEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LifeEventDetailsCopyWith<$Res> get details {
  
  return $LifeEventDetailsCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}


/// Adds pattern-matching-related methods to [LifeEvent].
extension LifeEventPatterns on LifeEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeEvent value)  $default,){
final _that = this;
switch (_that) {
case _LifeEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeEvent value)?  $default,){
final _that = this;
switch (_that) {
case _LifeEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int version,  LifeEventDetails details,  int? syncedVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeEvent() when $default != null:
return $default(_that.id,_that.version,_that.details,_that.syncedVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int version,  LifeEventDetails details,  int? syncedVersion)  $default,) {final _that = this;
switch (_that) {
case _LifeEvent():
return $default(_that.id,_that.version,_that.details,_that.syncedVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int version,  LifeEventDetails details,  int? syncedVersion)?  $default,) {final _that = this;
switch (_that) {
case _LifeEvent() when $default != null:
return $default(_that.id,_that.version,_that.details,_that.syncedVersion);case _:
  return null;

}
}

}

/// @nodoc


class _LifeEvent extends LifeEvent {
  const _LifeEvent({required this.id, required this.version, required this.details, this.syncedVersion}): super._();
  

@override final  String id;
/// 1 when created, plus one for each saved change.
@override final  int version;
@override final  LifeEventDetails details;
/// The highest version the server confirmed; `null` until the first.
@override final  int? syncedVersion;

/// Create a copy of LifeEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeEventCopyWith<_LifeEvent> get copyWith => __$LifeEventCopyWithImpl<_LifeEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.version, version) || other.version == version)&&(identical(other.details, details) || other.details == details)&&(identical(other.syncedVersion, syncedVersion) || other.syncedVersion == syncedVersion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,version,details,syncedVersion);
}

@override
String toString() {
    return 'LifeEvent(id: $id, version: $version, details: $details, syncedVersion: $syncedVersion)';
}


}

/// @nodoc
abstract mixin class _$LifeEventCopyWith<$Res> implements $LifeEventCopyWith<$Res> {
  factory _$LifeEventCopyWith(_LifeEvent value, $Res Function(_LifeEvent) _then) = __$LifeEventCopyWithImpl;
@override @useResult
$Res call({
 String id, int version, LifeEventDetails details, int? syncedVersion
});


@override $LifeEventDetailsCopyWith<$Res> get details;

}
/// @nodoc
class __$LifeEventCopyWithImpl<$Res>
    implements _$LifeEventCopyWith<$Res> {
  __$LifeEventCopyWithImpl(this._self, this._then);

  final _LifeEvent _self;
  final $Res Function(_LifeEvent) _then;

/// Create a copy of LifeEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? version = null,Object? details = null,Object? syncedVersion = freezed,}) {
  return _then(_LifeEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as LifeEventDetails,syncedVersion: freezed == syncedVersion ? _self.syncedVersion : syncedVersion // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of LifeEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LifeEventDetailsCopyWith<$Res> get details {
  
  return $LifeEventDetailsCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}

/// @nodoc
mixin _$QuickChoice {

 LifeEventType get type; String get choice; String? get amount; Duration? get duration;
/// Create a copy of QuickChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuickChoiceCopyWith<QuickChoice> get copyWith => _$QuickChoiceCopyWithImpl<QuickChoice>(this as QuickChoice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as QuickChoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickChoice&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.choice, _this.choice) || other.choice == _this.choice)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.duration, _this.duration) || other.duration == _this.duration));
}


@override
int get hashCode {
  final _this = this as QuickChoice;
  return Object.hash(runtimeType,_this.type,_this.choice,_this.amount,_this.duration);
}

@override
String toString() {
  final _this = this as QuickChoice;
  return 'QuickChoice(type: ${_this.type}, choice: ${_this.choice}, amount: ${_this.amount}, duration: ${_this.duration})';
}


}

/// @nodoc
abstract mixin class $QuickChoiceCopyWith<$Res>  {
  factory $QuickChoiceCopyWith(QuickChoice value, $Res Function(QuickChoice) _then) = _$QuickChoiceCopyWithImpl;
@useResult
$Res call({
 LifeEventType type, String choice, String? amount, Duration? duration
});




}
/// @nodoc
class _$QuickChoiceCopyWithImpl<$Res>
    implements $QuickChoiceCopyWith<$Res> {
  _$QuickChoiceCopyWithImpl(this._self, this._then);

  final QuickChoice _self;
  final $Res Function(QuickChoice) _then;

/// Create a copy of QuickChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? choice = null,Object? amount = freezed,Object? duration = freezed,}) {
  return _then(QuickChoice(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LifeEventType,choice: null == choice ? _self.choice : choice // ignore: cast_nullable_to_non_nullable
as String,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}

}


/// Adds pattern-matching-related methods to [QuickChoice].
extension QuickChoicePatterns on QuickChoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuickChoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuickChoice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuickChoice value)  $default,){
final _that = this;
switch (_that) {
case _QuickChoice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuickChoice value)?  $default,){
final _that = this;
switch (_that) {
case _QuickChoice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LifeEventType type,  String choice,  String? amount,  Duration? duration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuickChoice() when $default != null:
return $default(_that.type,_that.choice,_that.amount,_that.duration);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LifeEventType type,  String choice,  String? amount,  Duration? duration)  $default,) {final _that = this;
switch (_that) {
case _QuickChoice():
return $default(_that.type,_that.choice,_that.amount,_that.duration);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LifeEventType type,  String choice,  String? amount,  Duration? duration)?  $default,) {final _that = this;
switch (_that) {
case _QuickChoice() when $default != null:
return $default(_that.type,_that.choice,_that.amount,_that.duration);case _:
  return null;

}
}

}

/// @nodoc


class _QuickChoice implements QuickChoice {
  const _QuickChoice({required this.type, required this.choice, this.amount, this.duration});
  

@override final  LifeEventType type;
@override final  String choice;
@override final  String? amount;
@override final  Duration? duration;

/// Create a copy of QuickChoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuickChoiceCopyWith<_QuickChoice> get copyWith => __$QuickChoiceCopyWithImpl<_QuickChoice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuickChoice&&(identical(other.type, type) || other.type == type)&&(identical(other.choice, choice) || other.choice == choice)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.duration, duration) || other.duration == duration));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,choice,amount,duration);
}

@override
String toString() {
    return 'QuickChoice(type: $type, choice: $choice, amount: $amount, duration: $duration)';
}


}

/// @nodoc
abstract mixin class _$QuickChoiceCopyWith<$Res> implements $QuickChoiceCopyWith<$Res> {
  factory _$QuickChoiceCopyWith(_QuickChoice value, $Res Function(_QuickChoice) _then) = __$QuickChoiceCopyWithImpl;
@override @useResult
$Res call({
 LifeEventType type, String choice, String? amount, Duration? duration
});




}
/// @nodoc
class __$QuickChoiceCopyWithImpl<$Res>
    implements _$QuickChoiceCopyWith<$Res> {
  __$QuickChoiceCopyWithImpl(this._self, this._then);

  final _QuickChoice _self;
  final $Res Function(_QuickChoice) _then;

/// Create a copy of QuickChoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? choice = null,Object? amount = freezed,Object? duration = freezed,}) {
  return _then(_QuickChoice(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as LifeEventType,choice: null == choice ? _self.choice : choice // ignore: cast_nullable_to_non_nullable
as String,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}


}

// dart format on
