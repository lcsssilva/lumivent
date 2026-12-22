// Stale live readings are shown muted, never faded: their text stays readable.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/ui/lumivent_colors.dart';
import 'package:lumivent/features/fans/domain/fans_config.dart';
import 'package:lumivent/features/fans/presentation/widgets/fan_curve_live.dart';
import 'package:lumivent/features/fans/presentation/widgets/fan_curve_painter.dart';
import 'package:lumivent/features/fans/presentation/widgets/fan_curve_plot.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const size = Size(600, 300);
  const colors = LumiventColors.dark;

  void Function(Canvas) paint({required bool stale}) =>
      (canvas) => FanCurvePainter(
        FansConfig.defaults()[0],
        FanCurveLive(
          temp: 50,
          rpm: 1000,
          duty: 50,
          tempLabel: '50 °C',
          stale: stale,
        ),
        FanCurvePlot(size),
        null,
        AppStrings.en,
        colors,
      ).paint(canvas, size);

  /// Some circle (curve points and marker) is drawn in [color].
  PaintPattern circleIn(Color color) => paints
    ..something(
      (method, arguments) =>
          method == #drawCircle &&
          (arguments[2] as Paint).color.toARGB32() == color.toARGB32(),
    );

  test('a fresh marker keeps its color', () {
    expect(paint(stale: false), circleIn(colors.ok));
  });

  test('a stale marker is muted, without a translucent layer', () {
    expect(paint(stale: true), paintsExactlyCountTimes(#saveLayer, 0));
    expect(paint(stale: true), circleIn(colors.muted));
    expect(paint(stale: true), isNot(circleIn(colors.ok)));
  });
}
