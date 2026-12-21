// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Alert {

 AlertKey get key; AlertSeverity get severity; AlertArea get area;/// When the alert fired (after its hold time).
 DateTime get since;/// Latest value of the condition (°C, rpm, bit mask), if it has one.
 double? get value;/// The limit crossed (°C), for threshold alerts.
 double? get threshold;/// Hardware or user-chosen name of the subject (an SSD model, a fan group
/// name, a device model). Data, never translated.
 String? get subjectName;
/// Create a copy of Alert
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertCopyWith<Alert> get copyWith => _$AlertCopyWithImpl<Alert>(this as Alert, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Alert;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Alert&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.severity, _this.severity) || other.severity == _this.severity)&&(identical(other.area, _this.area) || other.area == _this.area)&&(identical(other.since, _this.since) || other.since == _this.since)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.threshold, _this.threshold) || other.threshold == _this.threshold)&&(identical(other.subjectName, _this.subjectName) || other.subjectName == _this.subjectName));
}


@override
int get hashCode {
  final _this = this as Alert;
  return Object.hash(runtimeType,_this.key,_this.severity,_this.area,_this.since,_this.value,_this.threshold,_this.subjectName);
}

@override
String toString() {
  final _this = this as Alert;
  return 'Alert(key: ${_this.key}, severity: ${_this.severity}, area: ${_this.area}, since: ${_this.since}, value: ${_this.value}, threshold: ${_this.threshold}, subjectName: ${_this.subjectName})';
}


}

/// @nodoc
abstract mixin class $AlertCopyWith<$Res>  {
  factory $AlertCopyWith(Alert value, $Res Function(Alert) _then) = _$AlertCopyWithImpl;
@useResult
$Res call({
 AlertKey key, AlertSeverity severity, AlertArea area, DateTime since, double? value, double? threshold, String? subjectName
});




}
/// @nodoc
class _$AlertCopyWithImpl<$Res>
    implements $AlertCopyWith<$Res> {
  _$AlertCopyWithImpl(this._self, this._then);

  final Alert _self;
  final $Res Function(Alert) _then;

/// Create a copy of Alert
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? severity = null,Object? area = null,Object? since = null,Object? value = freezed,Object? threshold = freezed,Object? subjectName = freezed,}) {
  return _then(Alert(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as AlertKey,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as AlertSeverity,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as AlertArea,since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double?,threshold: freezed == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as double?,subjectName: freezed == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Alert].
extension AlertPatterns on Alert {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Alert value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Alert() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Alert value)  $default,){
final _that = this;
switch (_that) {
case _Alert():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Alert value)?  $default,){
final _that = this;
switch (_that) {
case _Alert() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AlertKey key,  AlertSeverity severity,  AlertArea area,  DateTime since,  double? value,  double? threshold,  String? subjectName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Alert() when $default != null:
return $default(_that.key,_that.severity,_that.area,_that.since,_that.value,_that.threshold,_that.subjectName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AlertKey key,  AlertSeverity severity,  AlertArea area,  DateTime since,  double? value,  double? threshold,  String? subjectName)  $default,) {final _that = this;
switch (_that) {
case _Alert():
return $default(_that.key,_that.severity,_that.area,_that.since,_that.value,_that.threshold,_that.subjectName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AlertKey key,  AlertSeverity severity,  AlertArea area,  DateTime since,  double? value,  double? threshold,  String? subjectName)?  $default,) {final _that = this;
switch (_that) {
case _Alert() when $default != null:
return $default(_that.key,_that.severity,_that.area,_that.since,_that.value,_that.threshold,_that.subjectName);case _:
  return null;

}
}

}

/// @nodoc


class _Alert implements Alert {
  const _Alert({required this.key, required this.severity, required this.area, required this.since, this.value, this.threshold, this.subjectName});
  

@override final  AlertKey key;
@override final  AlertSeverity severity;
@override final  AlertArea area;
/// When the alert fired (after its hold time).
@override final  DateTime since;
/// Latest value of the condition (°C, rpm, bit mask), if it has one.
@override final  double? value;
/// The limit crossed (°C), for threshold alerts.
@override final  double? threshold;
/// Hardware or user-chosen name of the subject (an SSD model, a fan group
/// name, a device model). Data, never translated.
@override final  String? subjectName;

/// Create a copy of Alert
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertCopyWith<_Alert> get copyWith => __$AlertCopyWithImpl<_Alert>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Alert&&(identical(other.key, key) || other.key == key)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.area, area) || other.area == area)&&(identical(other.since, since) || other.since == since)&&(identical(other.value, value) || other.value == value)&&(identical(other.threshold, threshold) || other.threshold == threshold)&&(identical(other.subjectName, subjectName) || other.subjectName == subjectName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,severity,area,since,value,threshold,subjectName);
}

@override
String toString() {
    return 'Alert(key: $key, severity: $severity, area: $area, since: $since, value: $value, threshold: $threshold, subjectName: $subjectName)';
}


}

/// @nodoc
abstract mixin class _$AlertCopyWith<$Res> implements $AlertCopyWith<$Res> {
  factory _$AlertCopyWith(_Alert value, $Res Function(_Alert) _then) = __$AlertCopyWithImpl;
@override @useResult
$Res call({
 AlertKey key, AlertSeverity severity, AlertArea area, DateTime since, double? value, double? threshold, String? subjectName
});




}
/// @nodoc
class __$AlertCopyWithImpl<$Res>
    implements _$AlertCopyWith<$Res> {
  __$AlertCopyWithImpl(this._self, this._then);

  final _Alert _self;
  final $Res Function(_Alert) _then;

/// Create a copy of Alert
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? severity = null,Object? area = null,Object? since = null,Object? value = freezed,Object? threshold = freezed,Object? subjectName = freezed,}) {
  return _then(_Alert(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as AlertKey,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as AlertSeverity,area: null == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as AlertArea,since: null == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double?,threshold: freezed == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as double?,subjectName: freezed == subjectName ? _self.subjectName : subjectName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
