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

  test('the text theme is the Inter scale in both brightnesses', () {
    const scale = {
      'displaySmall': (40.0, FontWeight.w600),
      'headlineSmall': (28.0, FontWeight.w600),
      'titleLarge': (18.0, FontWeight.w600),
      'titleMedium': (15.0, FontWeight.w600),
      'titleSmall': (13.5, FontWeight.w600),
      'bodyLarge': (14.0, FontWeight.w400),
      'bodyMedium': (13.0, FontWeight.w400),
      'bodySmall': (12.5, FontWeight.w400),
      'labelMedium': (12.0, FontWeight.w500),
      'labelSmall': (11.0, FontWeight.w400),
    };
    for (final brightness in Brightness.values) {
      final theme = buildTheme(brightness);
      final text = theme.textTheme;
      final roles = {
        'displaySmall': text.displaySmall,
        'headlineSmall': text.headlineSmall,
        'titleLarge': text.titleLarge,
        'titleMedium': text.titleMedium,
        'titleSmall': text.titleSmall,
        'bodyLarge': text.bodyLarge,
        'bodyMedium': text.bodyMedium,
        'bodySmall': text.bodySmall,
        'labelMedium': text.labelMedium,
        'labelSmall': text.labelSmall,
      };
      final palette = LumiventColors.of(brightness);
      for (final MapEntry(key: name, value: style) in roles.entries) {
        final (size, weight) = scale[name]!;
        expect(style?.fontFamily, 'Inter', reason: '$name family');
        expect(style?.fontSize, size, reason: '$name size');
        expect(style?.fontWeight, weight, reason: '$name weight');
        expect(style?.color, palette.text, reason: '$name color');
      }
    }
  });

  test('transient surfaces use the scale, not their own sizes', () {
    final theme = buildTheme(Brightness.dark);
    expect(theme.snackBarTheme.contentTextStyle?.fontSize, 13);
    expect(theme.popupMenuTheme.textStyle?.fontSize, 13);
    expect(theme.tooltipTheme.textStyle?.fontSize, 12.5);
  });
}
