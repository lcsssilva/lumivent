// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert_threshold.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AlertThreshold {

 bool get enabled; double get celsius;
/// Create a copy of AlertThreshold
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertThresholdCopyWith<AlertThreshold> get copyWith => _$AlertThresholdCopyWithImpl<AlertThreshold>(this as AlertThreshold, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AlertThreshold;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertThreshold&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.celsius, _this.celsius) || other.celsius == _this.celsius));
}


@override
int get hashCode {
  final _this = this as AlertThreshold;
  return Object.hash(runtimeType,_this.enabled,_this.celsius);
}

@override
String toString() {
  final _this = this as AlertThreshold;
  return 'AlertThreshold(enabled: ${_this.enabled}, celsius: ${_this.celsius})';
}


}

/// @nodoc
abstract mixin class $AlertThresholdCopyWith<$Res>  {
  factory $AlertThresholdCopyWith(AlertThreshold value, $Res Function(AlertThreshold) _then) = _$AlertThresholdCopyWithImpl;
@useResult
$Res call({
 bool enabled, double celsius
});




}
/// @nodoc
class _$AlertThresholdCopyWithImpl<$Res>
    implements $AlertThresholdCopyWith<$Res> {
  _$AlertThresholdCopyWithImpl(this._self, this._then);

  final AlertThreshold _self;
  final $Res Function(AlertThreshold) _then;

/// Create a copy of AlertThreshold
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? celsius = null,}) {
  return _then(AlertThreshold(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,celsius: null == celsius ? _self.celsius : celsius // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [AlertThreshold].
extension AlertThresholdPatterns on AlertThreshold {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertThreshold value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertThreshold() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertThreshold value)  $default,){
final _that = this;
switch (_that) {
case _AlertThreshold():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertThreshold value)?  $default,){
final _that = this;
switch (_that) {
case _AlertThreshold() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  double celsius)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertThreshold() when $default != null:
return $default(_that.enabled,_that.celsius);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  double celsius)  $default,) {final _that = this;
switch (_that) {
case _AlertThreshold():
return $default(_that.enabled,_that.celsius);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  double celsius)?  $default,) {final _that = this;
switch (_that) {
case _AlertThreshold() when $default != null:
return $default(_that.enabled,_that.celsius);case _:
  return null;

}
}

}

/// @nodoc


class _AlertThreshold implements AlertThreshold {
  const _AlertThreshold({this.enabled = true, required this.celsius});
  

@override@JsonKey() final  bool enabled;
@override final  double celsius;

/// Create a copy of AlertThreshold
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertThresholdCopyWith<_AlertThreshold> get copyWith => __$AlertThresholdCopyWithImpl<_AlertThreshold>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertThreshold&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.celsius, celsius) || other.celsius == celsius));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enabled,celsius);
}

@override
String toString() {
    return 'AlertThreshold(enabled: $enabled, celsius: $celsius)';
}


}

/// @nodoc
abstract mixin class _$AlertThresholdCopyWith<$Res> implements $AlertThresholdCopyWith<$Res> {
  factory _$AlertThresholdCopyWith(_AlertThreshold value, $Res Function(_AlertThreshold) _then) = __$AlertThresholdCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, double celsius
});




}
/// @nodoc
class __$AlertThresholdCopyWithImpl<$Res>
    implements _$AlertThresholdCopyWith<$Res> {
  __$AlertThresholdCopyWithImpl(this._self, this._then);

  final _AlertThreshold _self;
  final $Res Function(_AlertThreshold) _then;

/// Create a copy of AlertThreshold
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? celsius = null,}) {
  return _then(_AlertThreshold(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,celsius: null == celsius ? _self.celsius : celsius // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
