import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/lumivent_colors.dart';
import 'package:lumivent/core/ui/theme.dart';

/// WCAG relative luminance of a color. Flutter's `Color` channels are 0..1.
double _luminance(Color color) {
  double channel(double c) =>
      c <= .03928 ? c / 12.92 : math.pow((c + .055) / 1.055, 2.4).toDouble();
  return .2126 * channel(color.r) +
      .7152 * channel(color.g) +
      .0722 * channel(color.b);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + .05) / (lo + .05);
}

void main() {
  test('each brightness gets its own palette and Material scheme', () {
    final dark = buildTheme(Brightness.dark);
    final light = buildTheme(Brightness.light);

    expect(dark.brightness, Brightness.dark);
    expect(light.brightness, Brightness.light);
    expect(dark.extension<LumiventColors>(), LumiventColors.dark);
    expect(light.extension<LumiventColors>(), LumiventColors.light);
    expect(dark.scaffoldBackgroundColor, LumiventColors.dark.bg);
    expect(light.scaffoldBackgroundColor, LumiventColors.light.bg);
    expect(light.colorScheme.primary, LumiventColors.light.accent);
    expect(light.colorScheme.onSurface, LumiventColors.light.text);
  });

  test('the light palette is light and the dark one is dark', () {
    expect(_luminance(LumiventColors.light.bg), greaterThan(.5));
    expect(_luminance(LumiventColors.dark.bg), lessThan(.05));
    expect(
      _contrast(LumiventColors.light.text, LumiventColors.light.bg),
      greaterThan(7),
    );
  });

  test('every text role keeps its contrast on both palettes', () {
    for (final colors in [LumiventColors.dark, LumiventColors.light]) {
      final roles = {
        'text': colors.text,
        'muted': colors.muted,
        'accent': colors.accent,
        'accentHover': colors.accentHover,
        'ok': colors.ok,
        'warn': colors.warn,
        'danger': colors.danger,
      };
      for (final MapEntry(key: name, value: color) in roles.entries) {
        expect(
          _contrast(color, colors.surface),
          greaterThanOrEqualTo(4.5),
          reason: '$name on surface',
        );
        expect(
          _contrast(color, colors.bg),
          greaterThanOrEqualTo(4.5),
          reason: '$name on the window background',
        );
      }
    }
  });

  test('lerp moves every role between the two palettes', () {
    final middle = LumiventColors.dark.lerp(LumiventColors.light, .5);
    expect(middle.text, isNot(LumiventColors.dark.text));
    expect(middle.bg, isNot(LumiventColors.dark.bg));
    expect(middle.canvasBg, LumiventColors.dark.canvasBg);
  });
}
