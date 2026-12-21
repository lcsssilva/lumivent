// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alerts_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AlertsState {

 AlertsConfig get config;/// Most severe first, then oldest first.
 List<Alert> get active;/// Cleared alerts of this session, newest first, at most
/// [AlertsNotifier.historyCapacity]. Never persisted.
 List<AlertRecord> get history;
/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertsStateCopyWith<AlertsState> get copyWith => _$AlertsStateCopyWithImpl<AlertsState>(this as AlertsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AlertsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertsState&&(identical(other.config, _this.config) || other.config == _this.config)&&const DeepCollectionEquality().equals(other.active, _this.active)&&const DeepCollectionEquality().equals(other.history, _this.history));
}


@override
int get hashCode {
  final _this = this as AlertsState;
  return Object.hash(runtimeType,_this.config,const DeepCollectionEquality().hash(_this.active),const DeepCollectionEquality().hash(_this.history));
}

@override
String toString() {
  final _this = this as AlertsState;
  return 'AlertsState(config: ${_this.config}, active: ${_this.active}, history: ${_this.history})';
}


}

/// @nodoc
abstract mixin class $AlertsStateCopyWith<$Res>  {
  factory $AlertsStateCopyWith(AlertsState value, $Res Function(AlertsState) _then) = _$AlertsStateCopyWithImpl;
@useResult
$Res call({
 AlertsConfig config, List<Alert> active, List<AlertRecord> history
});


$AlertsConfigCopyWith<$Res> get config;

}
/// @nodoc
class _$AlertsStateCopyWithImpl<$Res>
    implements $AlertsStateCopyWith<$Res> {
  _$AlertsStateCopyWithImpl(this._self, this._then);

  final AlertsState _self;
  final $Res Function(AlertsState) _then;

/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? config = null,Object? active = null,Object? history = null,}) {
  return _then(AlertsState(
config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AlertsConfig,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as List<Alert>,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<AlertRecord>,
  ));
}
/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertsConfigCopyWith<$Res> get config {
  
  return $AlertsConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}


/// Adds pattern-matching-related methods to [AlertsState].
extension AlertsStatePatterns on AlertsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertsState value)  $default,){
final _that = this;
switch (_that) {
case _AlertsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertsState value)?  $default,){
final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AlertsConfig config,  List<Alert> active,  List<AlertRecord> history)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
return $default(_that.config,_that.active,_that.history);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AlertsConfig config,  List<Alert> active,  List<AlertRecord> history)  $default,) {final _that = this;
switch (_that) {
case _AlertsState():
return $default(_that.config,_that.active,_that.history);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AlertsConfig config,  List<Alert> active,  List<AlertRecord> history)?  $default,) {final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
return $default(_that.config,_that.active,_that.history);case _:
  return null;

}
}

}

/// @nodoc


class _AlertsState implements AlertsState {
  const _AlertsState({required this.config,  List<Alert> active = const <Alert>[],  List<AlertRecord> history = const <AlertRecord>[]}): _active = active,_history = history;
  

@override final  AlertsConfig config;
/// Most severe first, then oldest first.
 final  List<Alert> _active;
/// Most severe first, then oldest first.
@override@JsonKey() List<Alert> get active {
  if (_active is EqualUnmodifiableListView) return _active;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_active);
}

/// Cleared alerts of this session, newest first, at most
/// [AlertsNotifier.historyCapacity]. Never persisted.
 final  List<AlertRecord> _history;
/// Cleared alerts of this session, newest first, at most
/// [AlertsNotifier.historyCapacity]. Never persisted.
@override@JsonKey() List<AlertRecord> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}


/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertsStateCopyWith<_AlertsState> get copyWith => __$AlertsStateCopyWithImpl<_AlertsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertsState&&(identical(other.config, config) || other.config == config)&&const DeepCollectionEquality().equals(other.active, _active)&&const DeepCollectionEquality().equals(other.history, _history));
}


@override
int get hashCode {
    return Object.hash(runtimeType,config,const DeepCollectionEquality().hash(_active),const DeepCollectionEquality().hash(_history));
}

@override
String toString() {
    return 'AlertsState(config: $config, active: $active, history: $history)';
}


}

/// @nodoc
abstract mixin class _$AlertsStateCopyWith<$Res> implements $AlertsStateCopyWith<$Res> {
  factory _$AlertsStateCopyWith(_AlertsState value, $Res Function(_AlertsState) _then) = __$AlertsStateCopyWithImpl;
@override @useResult
$Res call({
 AlertsConfig config, List<Alert> active, List<AlertRecord> history
});


@override $AlertsConfigCopyWith<$Res> get config;

}
/// @nodoc
class __$AlertsStateCopyWithImpl<$Res>
    implements _$AlertsStateCopyWith<$Res> {
  __$AlertsStateCopyWithImpl(this._self, this._then);

  final _AlertsState _self;
  final $Res Function(_AlertsState) _then;

/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? config = null,Object? active = null,Object? history = null,}) {
  return _then(_AlertsState(
config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as AlertsConfig,active: null == active ? _self._active : active // ignore: cast_nullable_to_non_nullable
as List<Alert>,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<AlertRecord>,
  ));
}

/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertsConfigCopyWith<$Res> get config {
  
  return $AlertsConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}

// dart format on
