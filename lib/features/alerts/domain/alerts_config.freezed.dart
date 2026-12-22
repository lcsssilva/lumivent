// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alerts_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AlertsConfig {

/// Master switch: off, nothing is evaluated and nothing is shown.
 bool get enabled;/// Desktop notifications when an alert fires.
 bool get notifications;/// CPU temperature (Tctl).
 AlertThreshold get cpu;/// GPU hotspot (junction).
 AlertThreshold get gpu;/// NVMe temperature.
 AlertThreshold get ssd;/// Pump, hub fan, GPU fan, and safe-speed alerts.
 bool get fanAlerts;/// Device lost and stalled telemetry alerts.
 bool get deviceAlerts;/// SSD health and critical-warning alerts.
 bool get ssdHealthAlerts;
/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertsConfigCopyWith<AlertsConfig> get copyWith => _$AlertsConfigCopyWithImpl<AlertsConfig>(this as AlertsConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AlertsConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertsConfig&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.notifications, _this.notifications) || other.notifications == _this.notifications)&&(identical(other.cpu, _this.cpu) || other.cpu == _this.cpu)&&(identical(other.gpu, _this.gpu) || other.gpu == _this.gpu)&&(identical(other.ssd, _this.ssd) || other.ssd == _this.ssd)&&(identical(other.fanAlerts, _this.fanAlerts) || other.fanAlerts == _this.fanAlerts)&&(identical(other.deviceAlerts, _this.deviceAlerts) || other.deviceAlerts == _this.deviceAlerts)&&(identical(other.ssdHealthAlerts, _this.ssdHealthAlerts) || other.ssdHealthAlerts == _this.ssdHealthAlerts));
}


@override
int get hashCode {
  final _this = this as AlertsConfig;
  return Object.hash(runtimeType,_this.enabled,_this.notifications,_this.cpu,_this.gpu,_this.ssd,_this.fanAlerts,_this.deviceAlerts,_this.ssdHealthAlerts);
}

@override
String toString() {
  final _this = this as AlertsConfig;
  return 'AlertsConfig(enabled: ${_this.enabled}, notifications: ${_this.notifications}, cpu: ${_this.cpu}, gpu: ${_this.gpu}, ssd: ${_this.ssd}, fanAlerts: ${_this.fanAlerts}, deviceAlerts: ${_this.deviceAlerts}, ssdHealthAlerts: ${_this.ssdHealthAlerts})';
}


}

/// @nodoc
abstract mixin class $AlertsConfigCopyWith<$Res>  {
  factory $AlertsConfigCopyWith(AlertsConfig value, $Res Function(AlertsConfig) _then) = _$AlertsConfigCopyWithImpl;
@useResult
$Res call({
 bool enabled, bool notifications, AlertThreshold cpu, AlertThreshold gpu, AlertThreshold ssd, bool fanAlerts, bool deviceAlerts, bool ssdHealthAlerts
});


$AlertThresholdCopyWith<$Res> get cpu;$AlertThresholdCopyWith<$Res> get gpu;$AlertThresholdCopyWith<$Res> get ssd;

}
/// @nodoc
class _$AlertsConfigCopyWithImpl<$Res>
    implements $AlertsConfigCopyWith<$Res> {
  _$AlertsConfigCopyWithImpl(this._self, this._then);

  final AlertsConfig _self;
  final $Res Function(AlertsConfig) _then;

/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? notifications = null,Object? cpu = null,Object? gpu = null,Object? ssd = null,Object? fanAlerts = null,Object? deviceAlerts = null,Object? ssdHealthAlerts = null,}) {
  return _then(AlertsConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,notifications: null == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as bool,cpu: null == cpu ? _self.cpu : cpu // ignore: cast_nullable_to_non_nullable
as AlertThreshold,gpu: null == gpu ? _self.gpu : gpu // ignore: cast_nullable_to_non_nullable
as AlertThreshold,ssd: null == ssd ? _self.ssd : ssd // ignore: cast_nullable_to_non_nullable
as AlertThreshold,fanAlerts: null == fanAlerts ? _self.fanAlerts : fanAlerts // ignore: cast_nullable_to_non_nullable
as bool,deviceAlerts: null == deviceAlerts ? _self.deviceAlerts : deviceAlerts // ignore: cast_nullable_to_non_nullable
as bool,ssdHealthAlerts: null == ssdHealthAlerts ? _self.ssdHealthAlerts : ssdHealthAlerts // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertThresholdCopyWith<$Res> get cpu {
  
  return $AlertThresholdCopyWith<$Res>(_self.cpu, (value) {
    return _then(_self.copyWith(cpu: value));
  });
}/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertThresholdCopyWith<$Res> get gpu {
  
  return $AlertThresholdCopyWith<$Res>(_self.gpu, (value) {
    return _then(_self.copyWith(gpu: value));
  });
}/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertThresholdCopyWith<$Res> get ssd {
  
  return $AlertThresholdCopyWith<$Res>(_self.ssd, (value) {
    return _then(_self.copyWith(ssd: value));
  });
}
}


/// Adds pattern-matching-related methods to [AlertsConfig].
extension AlertsConfigPatterns on AlertsConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertsConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertsConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertsConfig value)  $default,){
final _that = this;
switch (_that) {
case _AlertsConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertsConfig value)?  $default,){
final _that = this;
switch (_that) {
case _AlertsConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  bool notifications,  AlertThreshold cpu,  AlertThreshold gpu,  AlertThreshold ssd,  bool fanAlerts,  bool deviceAlerts,  bool ssdHealthAlerts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertsConfig() when $default != null:
return $default(_that.enabled,_that.notifications,_that.cpu,_that.gpu,_that.ssd,_that.fanAlerts,_that.deviceAlerts,_that.ssdHealthAlerts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  bool notifications,  AlertThreshold cpu,  AlertThreshold gpu,  AlertThreshold ssd,  bool fanAlerts,  bool deviceAlerts,  bool ssdHealthAlerts)  $default,) {final _that = this;
switch (_that) {
case _AlertsConfig():
return $default(_that.enabled,_that.notifications,_that.cpu,_that.gpu,_that.ssd,_that.fanAlerts,_that.deviceAlerts,_that.ssdHealthAlerts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  bool notifications,  AlertThreshold cpu,  AlertThreshold gpu,  AlertThreshold ssd,  bool fanAlerts,  bool deviceAlerts,  bool ssdHealthAlerts)?  $default,) {final _that = this;
switch (_that) {
case _AlertsConfig() when $default != null:
return $default(_that.enabled,_that.notifications,_that.cpu,_that.gpu,_that.ssd,_that.fanAlerts,_that.deviceAlerts,_that.ssdHealthAlerts);case _:
  return null;

}
}

}

/// @nodoc


class _AlertsConfig implements AlertsConfig {
  const _AlertsConfig({this.enabled = true, this.notifications = true, this.cpu = const AlertThreshold(celsius: 95), this.gpu = const AlertThreshold(celsius: 105), this.ssd = const AlertThreshold(celsius: 75), this.fanAlerts = true, this.deviceAlerts = true, this.ssdHealthAlerts = true});
  

/// Master switch: off, nothing is evaluated and nothing is shown.
@override@JsonKey() final  bool enabled;
/// Desktop notifications when an alert fires.
@override@JsonKey() final  bool notifications;
/// CPU temperature (Tctl).
@override@JsonKey() final  AlertThreshold cpu;
/// GPU hotspot (junction).
@override@JsonKey() final  AlertThreshold gpu;
/// NVMe temperature.
@override@JsonKey() final  AlertThreshold ssd;
/// Pump, hub fan, GPU fan, and safe-speed alerts.
@override@JsonKey() final  bool fanAlerts;
/// Device lost and stalled telemetry alerts.
@override@JsonKey() final  bool deviceAlerts;
/// SSD health and critical-warning alerts.
@override@JsonKey() final  bool ssdHealthAlerts;

/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertsConfigCopyWith<_AlertsConfig> get copyWith => __$AlertsConfigCopyWithImpl<_AlertsConfig>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertsConfig&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.notifications, notifications) || other.notifications == notifications)&&(identical(other.cpu, cpu) || other.cpu == cpu)&&(identical(other.gpu, gpu) || other.gpu == gpu)&&(identical(other.ssd, ssd) || other.ssd == ssd)&&(identical(other.fanAlerts, fanAlerts) || other.fanAlerts == fanAlerts)&&(identical(other.deviceAlerts, deviceAlerts) || other.deviceAlerts == deviceAlerts)&&(identical(other.ssdHealthAlerts, ssdHealthAlerts) || other.ssdHealthAlerts == ssdHealthAlerts));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enabled,notifications,cpu,gpu,ssd,fanAlerts,deviceAlerts,ssdHealthAlerts);
}

@override
String toString() {
    return 'AlertsConfig(enabled: $enabled, notifications: $notifications, cpu: $cpu, gpu: $gpu, ssd: $ssd, fanAlerts: $fanAlerts, deviceAlerts: $deviceAlerts, ssdHealthAlerts: $ssdHealthAlerts)';
}


}

/// @nodoc
abstract mixin class _$AlertsConfigCopyWith<$Res> implements $AlertsConfigCopyWith<$Res> {
  factory _$AlertsConfigCopyWith(_AlertsConfig value, $Res Function(_AlertsConfig) _then) = __$AlertsConfigCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, bool notifications, AlertThreshold cpu, AlertThreshold gpu, AlertThreshold ssd, bool fanAlerts, bool deviceAlerts, bool ssdHealthAlerts
});


@override $AlertThresholdCopyWith<$Res> get cpu;@override $AlertThresholdCopyWith<$Res> get gpu;@override $AlertThresholdCopyWith<$Res> get ssd;

}
/// @nodoc
class __$AlertsConfigCopyWithImpl<$Res>
    implements _$AlertsConfigCopyWith<$Res> {
  __$AlertsConfigCopyWithImpl(this._self, this._then);

  final _AlertsConfig _self;
  final $Res Function(_AlertsConfig) _then;

/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? notifications = null,Object? cpu = null,Object? gpu = null,Object? ssd = null,Object? fanAlerts = null,Object? deviceAlerts = null,Object? ssdHealthAlerts = null,}) {
  return _then(_AlertsConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,notifications: null == notifications ? _self.notifications : notifications // ignore: cast_nullable_to_non_nullable
as bool,cpu: null == cpu ? _self.cpu : cpu // ignore: cast_nullable_to_non_nullable
as AlertThreshold,gpu: null == gpu ? _self.gpu : gpu // ignore: cast_nullable_to_non_nullable
as AlertThreshold,ssd: null == ssd ? _self.ssd : ssd // ignore: cast_nullable_to_non_nullable
as AlertThreshold,fanAlerts: null == fanAlerts ? _self.fanAlerts : fanAlerts // ignore: cast_nullable_to_non_nullable
as bool,deviceAlerts: null == deviceAlerts ? _self.deviceAlerts : deviceAlerts // ignore: cast_nullable_to_non_nullable
as bool,ssdHealthAlerts: null == ssdHealthAlerts ? _self.ssdHealthAlerts : ssdHealthAlerts // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertThresholdCopyWith<$Res> get cpu {
  
  return $AlertThresholdCopyWith<$Res>(_self.cpu, (value) {
    return _then(_self.copyWith(cpu: value));
  });
}/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertThresholdCopyWith<$Res> get gpu {
  
  return $AlertThresholdCopyWith<$Res>(_self.gpu, (value) {
    return _then(_self.copyWith(gpu: value));
  });
}/// Create a copy of AlertsConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AlertThresholdCopyWith<$Res> get ssd {
  
  return $AlertThresholdCopyWith<$Res>(_self.ssd, (value) {
    return _then(_self.copyWith(ssd: value));
  });
}
}

// dart format on
