// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSettings {

 ThemePreference get theme; LanguagePreference get language; DateTime? get onboardingCompletedAt;/// Check-in reminders (decision 0016); they also need the notifications
/// consent and the Android permission.
 bool get remindersEnabled;/// Local reminder times as minutes after midnight, sorted, at most
/// [maxReminderTimes].
 List<int> get reminderTimes;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.onboardingCompletedAt, _this.onboardingCompletedAt) || other.onboardingCompletedAt == _this.onboardingCompletedAt)&&(identical(other.remindersEnabled, _this.remindersEnabled) || other.remindersEnabled == _this.remindersEnabled)&&const DeepCollectionEquality().equals(other.reminderTimes, _this.reminderTimes));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hash(runtimeType,_this.theme,_this.language,_this.onboardingCompletedAt,_this.remindersEnabled,const DeepCollectionEquality().hash(_this.reminderTimes));
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(theme: ${_this.theme}, language: ${_this.language}, onboardingCompletedAt: ${_this.onboardingCompletedAt}, remindersEnabled: ${_this.remindersEnabled}, reminderTimes: ${_this.reminderTimes})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 ThemePreference theme, LanguagePreference language, DateTime? onboardingCompletedAt, bool remindersEnabled, List<int> reminderTimes
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? theme = null,Object? language = null,Object? onboardingCompletedAt = freezed,Object? remindersEnabled = null,Object? reminderTimes = null,}) {
  return _then(AppSettings(
theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as ThemePreference,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as LanguagePreference,onboardingCompletedAt: freezed == onboardingCompletedAt ? _self.onboardingCompletedAt : onboardingCompletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,remindersEnabled: null == remindersEnabled ? _self.remindersEnabled : remindersEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderTimes: null == reminderTimes ? _self.reminderTimes : reminderTimes // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ThemePreference theme,  LanguagePreference language,  DateTime? onboardingCompletedAt,  bool remindersEnabled,  List<int> reminderTimes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.theme,_that.language,_that.onboardingCompletedAt,_that.remindersEnabled,_that.reminderTimes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ThemePreference theme,  LanguagePreference language,  DateTime? onboardingCompletedAt,  bool remindersEnabled,  List<int> reminderTimes)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.theme,_that.language,_that.onboardingCompletedAt,_that.remindersEnabled,_that.reminderTimes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ThemePreference theme,  LanguagePreference language,  DateTime? onboardingCompletedAt,  bool remindersEnabled,  List<int> reminderTimes)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.theme,_that.language,_that.onboardingCompletedAt,_that.remindersEnabled,_that.reminderTimes);case _:
  return null;

}
}

}

/// @nodoc


class _AppSettings extends AppSettings {
  const _AppSettings({this.theme = ThemePreference.system, this.language = LanguagePreference.system, this.onboardingCompletedAt, this.remindersEnabled = false,  List<int> reminderTimes = const <int>[]}): _reminderTimes = reminderTimes,super._();
  

@override@JsonKey() final  ThemePreference theme;
@override@JsonKey() final  LanguagePreference language;
@override final  DateTime? onboardingCompletedAt;
/// Check-in reminders (decision 0016); they also need the notifications
/// consent and the Android permission.
@override@JsonKey() final  bool remindersEnabled;
/// Local reminder times as minutes after midnight, sorted, at most
/// [maxReminderTimes].
 final  List<int> _reminderTimes;
/// Local reminder times as minutes after midnight, sorted, at most
/// [maxReminderTimes].
@override@JsonKey() List<int> get reminderTimes {
  if (_reminderTimes is EqualUnmodifiableListView) return _reminderTimes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reminderTimes);
}


/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.language, language) || other.language == language)&&(identical(other.onboardingCompletedAt, onboardingCompletedAt) || other.onboardingCompletedAt == onboardingCompletedAt)&&(identical(other.remindersEnabled, remindersEnabled) || other.remindersEnabled == remindersEnabled)&&const DeepCollectionEquality().equals(other.reminderTimes, _reminderTimes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,theme,language,onboardingCompletedAt,remindersEnabled,const DeepCollectionEquality().hash(_reminderTimes));
}

@override
String toString() {
    return 'AppSettings(theme: $theme, language: $language, onboardingCompletedAt: $onboardingCompletedAt, remindersEnabled: $remindersEnabled, reminderTimes: $reminderTimes)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 ThemePreference theme, LanguagePreference language, DateTime? onboardingCompletedAt, bool remindersEnabled, List<int> reminderTimes
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? theme = null,Object? language = null,Object? onboardingCompletedAt = freezed,Object? remindersEnabled = null,Object? reminderTimes = null,}) {
  return _then(_AppSettings(
theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as ThemePreference,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as LanguagePreference,onboardingCompletedAt: freezed == onboardingCompletedAt ? _self.onboardingCompletedAt : onboardingCompletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,remindersEnabled: null == remindersEnabled ? _self.remindersEnabled : remindersEnabled // ignore: cast_nullable_to_non_nullable
as bool,reminderTimes: null == reminderTimes ? _self._reminderTimes : reminderTimes // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on
