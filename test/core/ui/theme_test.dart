import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/lumivent_colors.dart';
import 'package:lumivent/core/ui/status_pill.dart';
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
        expect(
          _contrast(color, colors.surface2),
          greaterThanOrEqualTo(4.5),
          reason: '$name on the raised surface',
        );
      }
    }
  });

  test('pills stay readable on every surface they are used on', () {
    for (final colors in [LumiventColors.dark, LumiventColors.light]) {
      final surfaces = {
        'bg': colors.bg,
        'surface': colors.surface,
        'surface2': colors.surface2,
      };
      final pills = {
        'muted': colors.muted,
        'accent': colors.accent,
        'ok': colors.ok,
        'warn': colors.warn,
        'danger': colors.danger,
      };
      for (final MapEntry(key: name, value: color) in pills.entries) {
        for (final MapEntry(key: surface, value: under) in surfaces.entries) {
          expect(
            _contrast(color, under),
            greaterThanOrEqualTo(4.5),
            reason: '$name text on $surface',
          );
          expect(
            _contrast(
              color,
              Color.alphaBlend(
                color.withValues(alpha: StatusPill.tintAlpha),
                under,
              ),
            ),
            greaterThanOrEqualTo(4.5),
            reason: '$name pill on $surface',
          );
        }
        // Pills over an effect thumbnail, whatever the image shows.
        for (final image in [Colors.black, Colors.white]) {
          expect(
            _contrast(
              color,
              Color.alphaBlend(
                colors.bg.withValues(alpha: StatusPill.overImageAlpha),
                image,
              ),
            ),
            greaterThanOrEqualTo(4.5),
            reason: '$name pill over an image',
          );
        }
      }
      // The alert count badge on the selected sidebar item.
      expect(
        _contrast(
          colors.danger,
          Color.alphaBlend(
            colors.danger.withValues(alpha: .15),
            colors.surface2,
          ),
        ),
        greaterThanOrEqualTo(4.5),
        reason: 'alert badge',
      );
    }
  });

  for (final brightness in Brightness.values) {
    test('keyboard focus draws a 2 px outline (${brightness.name})', () {
      final theme = buildTheme(brightness);
      final colors = LumiventColors.of(brightness);
      const focused = {WidgetState.focused};
      void expectRing(BorderSide? side, String reason) {
        expect(side?.width, 2, reason: reason);
        for (final under in [colors.bg, colors.surface, colors.surface2]) {
          expect(
            _contrast(side!.color, under),
            greaterThanOrEqualTo(3),
            reason: reason,
          );
        }
      }

      final buttons = {
        'filled': theme.filledButtonTheme.style,
        'outlined': theme.outlinedButtonTheme.style,
        'text': theme.textButtonTheme.style,
        'icon': theme.iconButtonTheme.style,
        'segmented': theme.segmentedButtonTheme.style,
      };
      for (final MapEntry(key: name, value: style) in buttons.entries) {
        expectRing(style?.side?.resolve(focused), name);
      }
      for (final selected in [false, true]) {
        final states = {...focused, if (selected) WidgetState.selected};
        expectRing(
          WidgetStateProperty.resolveAs(theme.chipTheme.side, states),
          'chip',
        );
        expect(theme.switchTheme.trackOutlineWidth!.resolve(states), 2);
        final outline = theme.switchTheme.trackOutlineColor!.resolve(states)!;
        expect(
          _contrast(outline, colors.surface),
          greaterThanOrEqualTo(3),
          reason: 'switch',
        );
      }
      // A segment is told apart from its neighbors, not only the whole group.
      expect(
        theme.segmentedButtonTheme.style!.textStyle!
            .resolve(focused)!
            .decoration,
        TextDecoration.underline,
      );
    });
  }

  test('lerp moves every role between the two palettes', () {
    final middle = LumiventColors.dark.lerp(LumiventColors.light, .5);
    expect(middle.text, isNot(LumiventColors.dark.text));
    expect(middle.bg, isNot(LumiventColors.dark.bg));
    expect(middle.canvasBg, LumiventColors.dark.canvasBg);
  });

  test('copyWith replaces only the given roles', () {
    final changed = LumiventColors.dark.copyWith(
      bg: LumiventColors.light.bg,
      accent: LumiventColors.light.accent,
      onAccent: LumiventColors.light.onAccent,
    );
    expect(changed.bg, LumiventColors.light.bg);
    expect(changed.accent, LumiventColors.light.accent);
    expect(changed.onAccent, LumiventColors.light.onAccent);
    expect(changed.surface, LumiventColors.dark.surface);
    expect(changed.text, LumiventColors.dark.text);
  });

  test(
    'lerp ignores another extension type and interpolates both palettes',
    () {
      final dark = LumiventColors.dark;
      final light = LumiventColors.light;
      expect(dark.lerp(null, .5), dark);
      final middle = dark.lerp(light, .5);
      expect(middle.surface, Color.lerp(dark.surface, light.surface, .5));
      expect(middle.border, Color.lerp(dark.border, light.border, .5));
      expect(middle.onAccent, Color.lerp(dark.onAccent, light.onAccent, .5));
      expect(
        middle.canvasSelection,
        Color.lerp(dark.canvasSelection, light.canvasSelection, .5),
      );
    },
  );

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
  for (final brightness in Brightness.values) {
    testWidgets('content on filled controls is readable (${brightness.name})', (
      tester,
    ) async {
      final theme = buildTheme(brightness);
      final surface = LumiventColors.of(brightness).surface;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                FilledButton(onPressed: () {}, child: const Text('primary')),
                FilledButton.tonal(
                  onPressed: () {},
                  child: const Text('tonal'),
                ),
                ChoiceChip(
                  label: const Text('chip'),
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Color foreground(String label) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(label),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;
      Color buttonFill(String label) => tester
          .widget<Material>(
            find
                .ancestor(of: find.text(label), matching: find.byType(Material))
                .first,
          )
          .color!;
      final chipFill =
          (tester
                      .widget<Ink>(
                        find.descendant(
                          of: find.byType(ChoiceChip),
                          matching: find.byType(Ink),
                        ),
                      )
                      .decoration!
                  as ShapeDecoration)
              .color!;

      final scheme = theme.colorScheme;
      final pairs = {
        'onPrimary': (scheme.onPrimary, scheme.primary),
        'onSecondary': (scheme.onSecondary, scheme.secondary),
        'onSecondaryContainer': (
          scheme.onSecondaryContainer,
          scheme.secondaryContainer,
        ),
        'filled button': (foreground('primary'), buttonFill('primary')),
        'tonal button': (foreground('tonal'), buttonFill('tonal')),
        'selected chip': (foreground('chip'), chipFill),
        'chip checkmark': (
          theme.chipTheme.checkmarkColor ?? scheme.onSecondaryContainer,
          chipFill,
        ),
      };
      for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
        expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: name);
      }

      // A selected chip reacts to hover and focus and keeps its label readable.
      for (final state in [WidgetState.hovered, WidgetState.focused]) {
        final tinted = theme.chipTheme.color!.resolve({
          WidgetState.selected,
          state,
        })!;
        expect(tinted, isNot(chipFill), reason: 'chip ${state.name}');
        expect(
          _contrast(foreground('chip'), tinted),
          greaterThanOrEqualTo(4.5),
          reason: 'chip ${state.name}',
        );
      }

      // Hover, focus, and press stay visible without hiding the label.
      final overlay = theme.filledButtonTheme.style!.overlayColor!;
      for (final state in [
        WidgetState.hovered,
        WidgetState.focused,
        WidgetState.pressed,
      ]) {
        for (final label in ['primary', 'tonal']) {
          final fill = buttonFill(label);
          final tinted = Color.alphaBlend(
            overlay.resolve({state})!,
            Color.alphaBlend(fill, surface),
          );
          expect(tinted, isNot(fill), reason: '$label ${state.name}');
          expect(
            _contrast(foreground(label), tinted),
            greaterThanOrEqualTo(4.5),
            reason: '$label ${state.name}',
          );
        }
      }
    });
  }
}
