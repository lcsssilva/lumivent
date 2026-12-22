import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/fans/domain/fan_curve.dart';
import 'package:lumivent/features/fans/domain/fan_curve_edits.dart';
import 'package:lumivent/features/fans/domain/fan_group_config.dart';
import 'package:lumivent/features/fans/domain/fan_point.dart';
import 'package:lumivent/features/fans/domain/fan_presets.dart';

const _standard = FanGroupConfig(group: 0, name: '');
const _fixed = FanGroupConfig(group: 0, name: '', preset: FanPreset.fixed);

FanGroupConfig _custom(List<FanPoint> points) => FanGroupConfig(
  group: 0,
  name: '',
  preset: FanPreset.custom,
  customPoints: points,
);

void main() {
  test('a move stays between the neighbors and within 0-100', () {
    // Standard: (25,20) (40,50) (55,62) (70,75) (90,100).
    expect(
      _standard.movePoint(1, temp: 99, percent: 140).points[1],
      const FanPoint(54, 100),
    );
    expect(
      _standard.movePoint(1, temp: 0, percent: -3).points[1],
      const FanPoint(26, 0),
    );
    expect(_standard.movePoint(0, temp: -9).points[0].temp, 0);
    expect(_standard.movePoint(4, temp: 200).points[4].temp, 100);
  });

  test('a move that changes nothing keeps the factory preset', () {
    expect(_standard.movePoint(1, temp: 40, percent: 50), same(_standard));
    expect(_standard.movePoint(9, percent: 1), same(_standard));
    expect(_standard.movePoint(1, percent: 51).preset, FanPreset.custom);
  });

  test('fixed mode only changes the speed', () {
    final moved = _fixed.movePoint(0, temp: 80, percent: 71.4);
    expect(moved.fixedPercent, 71);
    expect(moved.points.single, const FanPoint(50, 71));
  });

  test('add and remove respect the limits', () {
    expect(_standard.addPoint(30, 30).points, hasLength(6));
    expect(_standard.addPoint(40, 30), same(_standard));
    expect(_fixed.addPoint(30, 30), same(_fixed));
    final full = _custom([
      for (var i = 0; i < FanPresets.maxPoints; i++) FanPoint(i * 10, 50),
    ]);
    expect(full.addPoint(95, 50), same(full));
    expect(_standard.removePoint(0).points, hasLength(4));
    final single = _custom(const [FanPoint(40, 50)]);
    expect(single.removePoint(0), same(single));
  });

  test('the suggested point lands in a free gap next to the selection', () {
    // Halfway to the next point.
    expect(_standard.suggestedPoint(1), const FanPoint(48, 56));
    // The last point looks back.
    expect(_standard.suggestedPoint(4), const FanPoint(80, 88));
    expect(
      _custom(const [FanPoint(40, 50)]).suggestedPoint(0),
      const FanPoint(70, 50),
    );
    expect(
      _custom(const [FanPoint(99, 50), FanPoint(100, 60)]).suggestedPoint(0),
      const FanPoint(50, 50),
    );
    expect(_fixed.suggestedPoint(0), isNull);
  });
}
