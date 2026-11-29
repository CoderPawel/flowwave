// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'check_in.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CheckInValues {

 int get energy; int get focus; int get overload; int? get mood; int? get sleepiness; int? get stress; String? get note;
/// Create a copy of CheckInValues
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInValuesCopyWith<CheckInValues> get copyWith => _$CheckInValuesCopyWithImpl<CheckInValues>(this as CheckInValues, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CheckInValues;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckInValues&&(identical(other.energy, _this.energy) || other.energy == _this.energy)&&(identical(other.focus, _this.focus) || other.focus == _this.focus)&&(identical(other.overload, _this.overload) || other.overload == _this.overload)&&(identical(other.mood, _this.mood) || other.mood == _this.mood)&&(identical(other.sleepiness, _this.sleepiness) || other.sleepiness == _this.sleepiness)&&(identical(other.stress, _this.stress) || other.stress == _this.stress)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as CheckInValues;
  return Object.hash(runtimeType,_this.energy,_this.focus,_this.overload,_this.mood,_this.sleepiness,_this.stress,_this.note);
}

@override
String toString() {
  final _this = this as CheckInValues;
  return 'CheckInValues(energy: ${_this.energy}, focus: ${_this.focus}, overload: ${_this.overload}, mood: ${_this.mood}, sleepiness: ${_this.sleepiness}, stress: ${_this.stress}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $CheckInValuesCopyWith<$Res>  {
  factory $CheckInValuesCopyWith(CheckInValues value, $Res Function(CheckInValues) _then) = _$CheckInValuesCopyWithImpl;
@useResult
$Res call({
 int energy, int focus, int overload, int? mood, int? sleepiness, int? stress, String? note
});




}
/// @nodoc
class _$CheckInValuesCopyWithImpl<$Res>
    implements $CheckInValuesCopyWith<$Res> {
  _$CheckInValuesCopyWithImpl(this._self, this._then);

  final CheckInValues _self;
  final $Res Function(CheckInValues) _then;

/// Create a copy of CheckInValues
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? energy = null,Object? focus = null,Object? overload = null,Object? mood = freezed,Object? sleepiness = freezed,Object? stress = freezed,Object? note = freezed,}) {
  return _then(CheckInValues(
energy: null == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as int,focus: null == focus ? _self.focus : focus // ignore: cast_nullable_to_non_nullable
as int,overload: null == overload ? _self.overload : overload // ignore: cast_nullable_to_non_nullable
as int,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as int?,sleepiness: freezed == sleepiness ? _self.sleepiness : sleepiness // ignore: cast_nullable_to_non_nullable
as int?,stress: freezed == stress ? _self.stress : stress // ignore: cast_nullable_to_non_nullable
as int?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckInValues].
extension CheckInValuesPatterns on CheckInValues {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckInValues value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckInValues() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckInValues value)  $default,){
final _that = this;
switch (_that) {
case _CheckInValues():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckInValues value)?  $default,){
final _that = this;
switch (_that) {
case _CheckInValues() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int energy,  int focus,  int overload,  int? mood,  int? sleepiness,  int? stress,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckInValues() when $default != null:
return $default(_that.energy,_that.focus,_that.overload,_that.mood,_that.sleepiness,_that.stress,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int energy,  int focus,  int overload,  int? mood,  int? sleepiness,  int? stress,  String? note)  $default,) {final _that = this;
switch (_that) {
case _CheckInValues():
return $default(_that.energy,_that.focus,_that.overload,_that.mood,_that.sleepiness,_that.stress,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int energy,  int focus,  int overload,  int? mood,  int? sleepiness,  int? stress,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _CheckInValues() when $default != null:
return $default(_that.energy,_that.focus,_that.overload,_that.mood,_that.sleepiness,_that.stress,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _CheckInValues implements CheckInValues {
  const _CheckInValues({required this.energy, required this.focus, required this.overload, this.mood, this.sleepiness, this.stress, this.note});
  

@override final  int energy;
@override final  int focus;
@override final  int overload;
@override final  int? mood;
@override final  int? sleepiness;
@override final  int? stress;
@override final  String? note;

/// Create a copy of CheckInValues
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInValuesCopyWith<_CheckInValues> get copyWith => __$CheckInValuesCopyWithImpl<_CheckInValues>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckInValues&&(identical(other.energy, energy) || other.energy == energy)&&(identical(other.focus, focus) || other.focus == focus)&&(identical(other.overload, overload) || other.overload == overload)&&(identical(other.mood, mood) || other.mood == mood)&&(identical(other.sleepiness, sleepiness) || other.sleepiness == sleepiness)&&(identical(other.stress, stress) || other.stress == stress)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,energy,focus,overload,mood,sleepiness,stress,note);
}

@override
String toString() {
    return 'CheckInValues(energy: $energy, focus: $focus, overload: $overload, mood: $mood, sleepiness: $sleepiness, stress: $stress, note: $note)';
}


}

/// @nodoc
abstract mixin class _$CheckInValuesCopyWith<$Res> implements $CheckInValuesCopyWith<$Res> {
  factory _$CheckInValuesCopyWith(_CheckInValues value, $Res Function(_CheckInValues) _then) = __$CheckInValuesCopyWithImpl;
@override @useResult
$Res call({
 int energy, int focus, int overload, int? mood, int? sleepiness, int? stress, String? note
});




}
/// @nodoc
class __$CheckInValuesCopyWithImpl<$Res>
    implements _$CheckInValuesCopyWith<$Res> {
  __$CheckInValuesCopyWithImpl(this._self, this._then);

  final _CheckInValues _self;
  final $Res Function(_CheckInValues) _then;

/// Create a copy of CheckInValues
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? energy = null,Object? focus = null,Object? overload = null,Object? mood = freezed,Object? sleepiness = freezed,Object? stress = freezed,Object? note = freezed,}) {
  return _then(_CheckInValues(
energy: null == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as int,focus: null == focus ? _self.focus : focus // ignore: cast_nullable_to_non_nullable
as int,overload: null == overload ? _self.overload : overload // ignore: cast_nullable_to_non_nullable
as int,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as int?,sleepiness: freezed == sleepiness ? _self.sleepiness : sleepiness // ignore: cast_nullable_to_non_nullable
as int?,stress: freezed == stress ? _self.stress : stress // ignore: cast_nullable_to_non_nullable
as int?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CheckIn {

 String get id;/// 1 when created, plus one for each saved edit.
 int get version;/// When the check-in was first saved. Never changes.
 ZonedTimestamp get recordedAt;/// When the current version was saved.
 ZonedTimestamp get changedAt; CheckInValues get values;/// The highest version the server confirmed; `null` until the first.
 int? get syncedVersion;
/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckInCopyWith<CheckIn> get copyWith => _$CheckInCopyWithImpl<CheckIn>(this as CheckIn, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CheckIn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckIn&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.recordedAt, _this.recordedAt) || other.recordedAt == _this.recordedAt)&&(identical(other.changedAt, _this.changedAt) || other.changedAt == _this.changedAt)&&(identical(other.values, _this.values) || other.values == _this.values)&&(identical(other.syncedVersion, _this.syncedVersion) || other.syncedVersion == _this.syncedVersion));
}


@override
int get hashCode {
  final _this = this as CheckIn;
  return Object.hash(runtimeType,_this.id,_this.version,_this.recordedAt,_this.changedAt,_this.values,_this.syncedVersion);
}

@override
String toString() {
  final _this = this as CheckIn;
  return 'CheckIn(id: ${_this.id}, version: ${_this.version}, recordedAt: ${_this.recordedAt}, changedAt: ${_this.changedAt}, values: ${_this.values}, syncedVersion: ${_this.syncedVersion})';
}


}

/// @nodoc
abstract mixin class $CheckInCopyWith<$Res>  {
  factory $CheckInCopyWith(CheckIn value, $Res Function(CheckIn) _then) = _$CheckInCopyWithImpl;
@useResult
$Res call({
 String id, int version, ZonedTimestamp recordedAt, ZonedTimestamp changedAt, CheckInValues values, int? syncedVersion
});


$ZonedTimestampCopyWith<$Res> get recordedAt;$ZonedTimestampCopyWith<$Res> get changedAt;$CheckInValuesCopyWith<$Res> get values;

}
/// @nodoc
class _$CheckInCopyWithImpl<$Res>
    implements $CheckInCopyWith<$Res> {
  _$CheckInCopyWithImpl(this._self, this._then);

  final CheckIn _self;
  final $Res Function(CheckIn) _then;

/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? version = null,Object? recordedAt = null,Object? changedAt = null,Object? values = null,Object? syncedVersion = freezed,}) {
  return _then(CheckIn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as ZonedTimestamp,changedAt: null == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as ZonedTimestamp,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as CheckInValues,syncedVersion: freezed == syncedVersion ? _self.syncedVersion : syncedVersion // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ZonedTimestampCopyWith<$Res> get recordedAt {
  
  return $ZonedTimestampCopyWith<$Res>(_self.recordedAt, (value) {
    return _then(_self.copyWith(recordedAt: value));
  });
}/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ZonedTimestampCopyWith<$Res> get changedAt {
  
  return $ZonedTimestampCopyWith<$Res>(_self.changedAt, (value) {
    return _then(_self.copyWith(changedAt: value));
  });
}/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckInValuesCopyWith<$Res> get values {
  
  return $CheckInValuesCopyWith<$Res>(_self.values, (value) {
    return _then(_self.copyWith(values: value));
  });
}
}


/// Adds pattern-matching-related methods to [CheckIn].
extension CheckInPatterns on CheckIn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CheckIn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CheckIn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CheckIn value)  $default,){
final _that = this;
switch (_that) {
case _CheckIn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CheckIn value)?  $default,){
final _that = this;
switch (_that) {
case _CheckIn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int version,  ZonedTimestamp recordedAt,  ZonedTimestamp changedAt,  CheckInValues values,  int? syncedVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CheckIn() when $default != null:
return $default(_that.id,_that.version,_that.recordedAt,_that.changedAt,_that.values,_that.syncedVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int version,  ZonedTimestamp recordedAt,  ZonedTimestamp changedAt,  CheckInValues values,  int? syncedVersion)  $default,) {final _that = this;
switch (_that) {
case _CheckIn():
return $default(_that.id,_that.version,_that.recordedAt,_that.changedAt,_that.values,_that.syncedVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int version,  ZonedTimestamp recordedAt,  ZonedTimestamp changedAt,  CheckInValues values,  int? syncedVersion)?  $default,) {final _that = this;
switch (_that) {
case _CheckIn() when $default != null:
return $default(_that.id,_that.version,_that.recordedAt,_that.changedAt,_that.values,_that.syncedVersion);case _:
  return null;

}
}

}

/// @nodoc


class _CheckIn extends CheckIn {
  const _CheckIn({required this.id, required this.version, required this.recordedAt, required this.changedAt, required this.values, this.syncedVersion}): super._();
  

@override final  String id;
/// 1 when created, plus one for each saved edit.
@override final  int version;
/// When the check-in was first saved. Never changes.
@override final  ZonedTimestamp recordedAt;
/// When the current version was saved.
@override final  ZonedTimestamp changedAt;
@override final  CheckInValues values;
/// The highest version the server confirmed; `null` until the first.
@override final  int? syncedVersion;

/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckInCopyWith<_CheckIn> get copyWith => __$CheckInCopyWithImpl<_CheckIn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckIn&&(identical(other.id, id) || other.id == id)&&(identical(other.version, version) || other.version == version)&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt)&&(identical(other.changedAt, changedAt) || other.changedAt == changedAt)&&(identical(other.values, values) || other.values == values)&&(identical(other.syncedVersion, syncedVersion) || other.syncedVersion == syncedVersion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,version,recordedAt,changedAt,values,syncedVersion);
}

@override
String toString() {
    return 'CheckIn(id: $id, version: $version, recordedAt: $recordedAt, changedAt: $changedAt, values: $values, syncedVersion: $syncedVersion)';
}


}

/// @nodoc
abstract mixin class _$CheckInCopyWith<$Res> implements $CheckInCopyWith<$Res> {
  factory _$CheckInCopyWith(_CheckIn value, $Res Function(_CheckIn) _then) = __$CheckInCopyWithImpl;
@override @useResult
$Res call({
 String id, int version, ZonedTimestamp recordedAt, ZonedTimestamp changedAt, CheckInValues values, int? syncedVersion
});


@override $ZonedTimestampCopyWith<$Res> get recordedAt;@override $ZonedTimestampCopyWith<$Res> get changedAt;@override $CheckInValuesCopyWith<$Res> get values;

}
/// @nodoc
class __$CheckInCopyWithImpl<$Res>
    implements _$CheckInCopyWith<$Res> {
  __$CheckInCopyWithImpl(this._self, this._then);

  final _CheckIn _self;
  final $Res Function(_CheckIn) _then;

/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? version = null,Object? recordedAt = null,Object? changedAt = null,Object? values = null,Object? syncedVersion = freezed,}) {
  return _then(_CheckIn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as ZonedTimestamp,changedAt: null == changedAt ? _self.changedAt : changedAt // ignore: cast_nullable_to_non_nullable
as ZonedTimestamp,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as CheckInValues,syncedVersion: freezed == syncedVersion ? _self.syncedVersion : syncedVersion // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ZonedTimestampCopyWith<$Res> get recordedAt {
  
  return $ZonedTimestampCopyWith<$Res>(_self.recordedAt, (value) {
    return _then(_self.copyWith(recordedAt: value));
  });
}/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ZonedTimestampCopyWith<$Res> get changedAt {
  
  return $ZonedTimestampCopyWith<$Res>(_self.changedAt, (value) {
    return _then(_self.copyWith(changedAt: value));
  });
}/// Create a copy of CheckIn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CheckInValuesCopyWith<$Res> get values {
  
  return $CheckInValuesCopyWith<$Res>(_self.values, (value) {
    return _then(_self.copyWith(values: value));
  });
}
}

// dart format on
