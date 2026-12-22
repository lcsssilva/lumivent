// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AlertRecord {

 Alert get alert; DateTime get resolvedAt;
/// Create a copy of AlertRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertRecordCopyWith<AlertRecord> get copyWith => _$AlertRecordCopyWithImpl<AlertRecord>(this as AlertRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AlertRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertRecord&&(identical(other.alert, _this.alert) || other.alert == _this.alert)&&(identical(other.resolvedAt, _this.resolvedAt) || other.resolvedAt == _this.resolvedAt));
}


@override
int get hashCode {
  final _this = this as AlertRecord;
  return Object.hash(runtimeType,_this.alert,_this.resolvedAt);
}

@override
String toString() {
  final _this = this as AlertRecord;
  return 'AlertRecord(alert: ${_this.alert}, resolvedAt: ${_this.resolvedAt})';
}


}

/// @nodoc
abstract mixin class $AlertRecordCopyWith<$Res>  {
  factory $AlertRecordCopyWith(AlertRecord value, $Res Function(AlertRecord) _then) = _$AlertRecordCopyWithImpl;
@useResult
$Res call({
 Alert alert, DateTime resolvedAt
});


$AlertCopyWith<$Res> get alert;

}
/// @nodoc
class _$AlertRecordCopyWithImpl<$Res>
    implements $AlertRecordCopyWith<$Res> {
  _$AlertRecordCopyWithImpl(this._self, this._then);

  final AlertRecord _self;
  final $Res Function(AlertRecord) _then;

/// Create a copy of AlertRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? alert = null,Object? resolvedAt = null,}) {
  return _then(AlertRecord(
alert: null == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as Alert,resolvedAt: null == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of AlertRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertCopyWith<$Res> get alert {
  
  return $AlertCopyWith<$Res>(_self.alert, (value) {
    return _then(_self.copyWith(alert: value));
  });
}
}


/// Adds pattern-matching-related methods to [AlertRecord].
extension AlertRecordPatterns on AlertRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertRecord value)  $default,){
final _that = this;
switch (_that) {
case _AlertRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertRecord value)?  $default,){
final _that = this;
switch (_that) {
case _AlertRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Alert alert,  DateTime resolvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertRecord() when $default != null:
return $default(_that.alert,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Alert alert,  DateTime resolvedAt)  $default,) {final _that = this;
switch (_that) {
case _AlertRecord():
return $default(_that.alert,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Alert alert,  DateTime resolvedAt)?  $default,) {final _that = this;
switch (_that) {
case _AlertRecord() when $default != null:
return $default(_that.alert,_that.resolvedAt);case _:
  return null;

}
}

}

/// @nodoc


class _AlertRecord implements AlertRecord {
  const _AlertRecord({required this.alert, required this.resolvedAt});
  

@override final  Alert alert;
@override final  DateTime resolvedAt;

/// Create a copy of AlertRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertRecordCopyWith<_AlertRecord> get copyWith => __$AlertRecordCopyWithImpl<_AlertRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertRecord&&(identical(other.alert, alert) || other.alert == alert)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,alert,resolvedAt);
}

@override
String toString() {
    return 'AlertRecord(alert: $alert, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class _$AlertRecordCopyWith<$Res> implements $AlertRecordCopyWith<$Res> {
  factory _$AlertRecordCopyWith(_AlertRecord value, $Res Function(_AlertRecord) _then) = __$AlertRecordCopyWithImpl;
@override @useResult
$Res call({
 Alert alert, DateTime resolvedAt
});


@override $AlertCopyWith<$Res> get alert;

}
/// @nodoc
class __$AlertRecordCopyWithImpl<$Res>
    implements _$AlertRecordCopyWith<$Res> {
  __$AlertRecordCopyWithImpl(this._self, this._then);

  final _AlertRecord _self;
  final $Res Function(_AlertRecord) _then;

/// Create a copy of AlertRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? alert = null,Object? resolvedAt = null,}) {
  return _then(_AlertRecord(
alert: null == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as Alert,resolvedAt: null == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of AlertRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertCopyWith<$Res> get alert {
  
  return $AlertCopyWith<$Res>(_self.alert, (value) {
    return _then(_self.copyWith(alert: value));
  });
}
}

// dart format on
