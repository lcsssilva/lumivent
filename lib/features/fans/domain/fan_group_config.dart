import 'dart:math' as math;

import 'fan_curve.dart';
import 'fan_point.dart';
import 'fan_presets.dart';
import 'rpm_phase.dart';
import 'fan_response.dart';
import 'fan_group.dart';

/// Group configuration (hub port, up to 6 fans in series).
class FanGroupConfig {
  const FanGroupConfig({
    required this.group,
    required this.name,
    this.size = FanSize.mm120,
    this.preset = FanPreset.standard,
    this.customPoints = FanPresets.standard,
    this.userPoints = const {},
    this.fixedPercent = FanPresets.defaultFixedPercent,
    this.startStop = false,
    this.source = FanTempSource.cpuTctl,
    this.response = FanResponse.normal,
  });

  /// Group index in the hub, 0–3.
  final int group;
  final String name;
  final FanSize size;
  final FanPreset preset;

  /// Points for preset [FanPreset.custom].
  final List<FanPoint> customPoints;

  /// Saved points for UserDefine 1–4 (missing means factory points).
  final Map<FanPreset, List<FanPoint>> userPoints;

  /// Fixed mode speed, in %.
  final double fixedPercent;

  /// Stop the fan below the first point (duty 1).
  final bool startStop;
  final FanTempSource source;

  /// How quickly the fan follows temperature (averaging and ramping).
  final FanResponse response;

  /// Editable points for the active curve (one point at 50 °C in Fixed mode).
  /// Never empty: an empty saved list means the factory points.
  List<FanPoint> get points {
    if (preset == FanPreset.fixed) return [FanPoint(50, fixedPercent)];
    final saved = preset == FanPreset.custom
        ? customPoints
        : userPoints[preset];
    return saved == null || saved.isEmpty ? FanPresets.defaults(preset) : saved;
  }

  /// RPM phases interpolated by the engine loop.
  List<RpmPhase> get phases => preset == FanPreset.fixed
      ? fixedRpmPhases(fixedPercent, size)
      : toRpmPhases(points, size, startStop: startStop);

  int targetRpm(double temp) => calculateSpeed(phases, temp);
  int duty(double temp) => dutyFor(targetRpm(temp), size);

  /// Replaces active curve points. A factory preset becomes [FanPreset.custom];
  /// UserDefine points are saved under that preset; Fixed mode only uses the
  /// first point percentage. Limited to [FanPresets.maxPoints].
  FanGroupConfig withPoints(List<FanPoint> points) {
    final pts = ([...points]..sort((a, b) => a.temp.compareTo(b.temp)))
        .take(FanPresets.maxPoints)
        .toList();
    if (preset == FanPreset.fixed) {
      return pts.isEmpty ? this : copyWith(fixedPercent: pts.first.percent);
    }
    if (preset.isUser) {
      return copyWith(userPoints: {...userPoints, preset: pts});
    }
    return copyWith(preset: FanPreset.custom, customPoints: pts);
  }

  /// Duty left on the hub when the app exits (the hub cannot run a curve by
  /// itself, and has no watchdog): this group's own curve at [temp], ignoring
  /// start/stop, but never below the factory Quiet curve at [temp], so a Fixed
  /// 0 % or a curve with 0 % points never leaves a fan stopped with nobody in
  /// control. Without a temperature, uses Standard at 70 °C. While the app
  /// runs, [duty] applies the user's curve as is.
  int exitDuty(double? temp) {
    if (temp == null) return _dutyAt(FanPresets.standard, 70);
    final own = preset == FanPreset.fixed ? duty(temp) : _dutyAt(points, temp);
    return math.max(own, _dutyAt(FanPresets.quiet, temp));
  }

  /// Duty of [curve] at [temp] for this fan size, without start/stop.
  int _dutyAt(List<FanPoint> curve, double temp) => dutyFor(
    calculateSpeed(toRpmPhases(curve, size, startStop: false), temp),
    size,
  );

  /// Copies the curve (preset, points, start/stop, source, and response) from
  /// [other], keeping group, name, and size.
  FanGroupConfig withCurveOf(FanGroupConfig other) => copyWith(
    preset: other.preset,
    customPoints: other.customPoints,
    userPoints: other.userPoints,
    fixedPercent: other.fixedPercent,
    startStop: other.startStop,
    source: other.source,
    response: other.response,
  );

  /// Whether the curve (preset, every saved point list, start/stop, source,
  /// and response) equals that of [other]; name and size are ignored.
  bool hasCurveOf(FanGroupConfig other) =>
      preset == other.preset &&
      _samePoints(customPoints, other.customPoints) &&
      _sameUserPoints(userPoints, other.userPoints) &&
      fixedPercent == other.fixedPercent &&
      startStop == other.startStop &&
      source == other.source &&
      response == other.response;

  /// The same settings on hub port [group] (the fans moved to another port).
  FanGroupConfig onGroup(int group) => FanGroupConfig(
    group: group,
    name: name,
    size: size,
    preset: preset,
    customPoints: customPoints,
    userPoints: userPoints,
    fixedPercent: fixedPercent,
    startStop: startStop,
    source: source,
    response: response,
  );

  FanGroupConfig copyWith({
    String? name,
    FanSize? size,
    FanPreset? preset,
    List<FanPoint>? customPoints,
    Map<FanPreset, List<FanPoint>>? userPoints,
    double? fixedPercent,
    bool? startStop,
    FanTempSource? source,
    FanResponse? response,
  }) => FanGroupConfig(
    group: group,
    name: name ?? this.name,
    size: size ?? this.size,
    preset: preset ?? this.preset,
    customPoints: customPoints ?? this.customPoints,
    userPoints: userPoints ?? this.userPoints,
    fixedPercent: fixedPercent ?? this.fixedPercent,
    startStop: startStop ?? this.startStop,
    source: source ?? this.source,
    response: response ?? this.response,
  );
}

bool _samePoints(List<FanPoint> a, List<FanPoint> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _sameUserPoints(
  Map<FanPreset, List<FanPoint>> a,
  Map<FanPreset, List<FanPoint>> b,
) {
  if (a.length != b.length) return false;
  for (final MapEntry(:key, :value) in a.entries) {
    final other = b[key];
    if (other == null || !_samePoints(value, other)) return false;
  }
  return true;
}
