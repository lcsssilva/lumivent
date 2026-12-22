import 'dart:math' as math;

import 'fan_curve.dart';
import 'fan_group_config.dart';
import 'fan_point.dart';
import 'fan_presets.dart';

/// The user's edits of the active curve, with the limits shared by the mouse
/// and the keyboard. An edit that changes nothing returns this configuration,
/// so a factory preset does not turn into a custom one.
extension FanCurveEdits on FanGroupConfig {
  /// Smallest temperature distance between two points, in °C.
  static const _minGap = 1.0;

  /// Moves point [index]. The temperature stays between its neighbors and the
  /// speed within 0–100 %; fixed mode only changes the speed.
  FanGroupConfig movePoint(int index, {double? temp, double? percent}) {
    final pts = [...points];
    if (index < 0 || index >= pts.length) return this;
    var nextTemp = pts[index].temp;
    if (temp != null && preset != FanPreset.fixed) {
      final min = index == 0 ? 0.0 : pts[index - 1].temp + _minGap;
      final max = index == pts.length - 1
          ? 100.0
          : pts[index + 1].temp - _minGap;
      nextTemp = temp.roundToDouble().clamp(min, math.max(min, max));
    }
    final next = FanPoint(
      nextTemp,
      percent == null
          ? pts[index].percent
          : percent.roundToDouble().clamp(0.0, 100.0),
    );
    if (next == pts[index]) return this;
    pts[index] = next;
    return withPoints(pts);
  }

  /// Adds a point, unless the mode is fixed, the curve is full, or another
  /// point already has that temperature.
  FanGroupConfig addPoint(double temp, double percent) {
    final rounded = temp.roundToDouble().clamp(0.0, 100.0);
    if (preset == FanPreset.fixed ||
        points.length >= FanPresets.maxPoints ||
        points.any((p) => (p.temp - rounded).abs() < _minGap)) {
      return this;
    }
    return withPoints([
      ...points,
      FanPoint(rounded, percent.roundToDouble().clamp(0.0, 100.0)),
    ]);
  }

  /// Removes point [index]; the curve keeps at least one point.
  FanGroupConfig removePoint(int index) {
    if (preset == FanPreset.fixed ||
        points.length <= 1 ||
        index < 0 ||
        index >= points.length) {
      return this;
    }
    return withPoints([...points]..removeAt(index));
  }

  /// Where a point added from the keyboard next to point [index] goes: halfway
  /// to the next point, else to the previous one, else halfway to the end of
  /// the temperature range. `null` in fixed mode or without a free gap.
  FanPoint? suggestedPoint(int index) {
    final pts = points;
    if (preset == FanPreset.fixed || index < 0 || index >= pts.length) {
      return null;
    }
    final point = pts[index];
    FanPoint? halfway(FanPoint other) =>
        (other.temp - point.temp).abs() < 2 * _minGap
        ? null
        : FanPoint(
            ((point.temp + other.temp) / 2).roundToDouble(),
            ((point.percent + other.percent) / 2).roundToDouble(),
          );
    return (index + 1 < pts.length ? halfway(pts[index + 1]) : null) ??
        (index > 0 ? halfway(pts[index - 1]) : null) ??
        (index == pts.length - 1
            ? halfway(FanPoint(100, point.percent))
            : null) ??
        (index == 0 ? halfway(FanPoint(0, point.percent)) : null);
  }
}
