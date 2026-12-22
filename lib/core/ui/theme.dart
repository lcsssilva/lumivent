import 'package:material_ui/material_ui.dart';

import 'lumivent_colors.dart';
import 'we_sizes.dart';

/// Builds the theme of the app for [brightness].
///
/// The interface is a desktop tool: no tap ripples, visible scrollbars, hover
/// feedback on every clickable surface, and an accent focus ring, so the
/// keyboard and the mouse behave like the rest of the Linux desktop.
ThemeData buildTheme(Brightness brightness) {
  final c = LumiventColors.of(brightness);
  final dark = brightness == Brightness.dark;
  // The secondary emphasis of `FilledButton.tonal`: a tint of the accent, so a
  // repeated action (one per row or card) does not compete with the primary.
  final tonal = Color.alphaBlend(c.accent.withValues(alpha: .18), c.surface);
  final scheme = dark
      ? ColorScheme.dark(
          primary: c.accent,
          onPrimary: c.onAccent,
          secondary: c.accentHover,
          onSecondary: c.onAccent,
          secondaryContainer: tonal,
          onSecondaryContainer: c.text,
          surface: c.surface,
          onSurface: c.text,
          onSurfaceVariant: c.muted,
          surfaceContainerLowest: c.bg,
          surfaceContainerLow: c.surface,
          surfaceContainer: c.surface,
          surfaceContainerHigh: c.surface2,
          surfaceContainerHighest: c.surface2,
          outline: c.border,
          outlineVariant: c.border,
          error: c.danger,
        )
      : ColorScheme.light(
          primary: c.accent,
          onPrimary: c.onAccent,
          secondary: c.accentHover,
          onSecondary: c.onAccent,
          secondaryContainer: tonal,
          onSecondaryContainer: c.text,
          surface: c.surface,
          onSurface: c.text,
          onSurfaceVariant: c.muted,
          surfaceContainerLowest: c.bg,
          surfaceContainerLow: c.surface,
          surfaceContainer: c.surface,
          surfaceContainerHigh: c.surface2,
          surfaceContainerHighest: c.surface2,
          outline: c.border,
          outlineVariant: c.border,
          error: c.danger,
        );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.surface,
    dividerColor: c.border,
    hoverColor: c.text.withValues(alpha: .05),
    highlightColor: c.text.withValues(alpha: .07),
    focusColor: c.accent.withValues(alpha: .28),
    splashFactory: NoSplash.splashFactory,
    visualDensity: VisualDensity.standard,
    extensions: [c],
  );
  final text = _textTheme(base.textTheme, c);
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(WeSizes.radius),
  );
  final popupShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  final popupSide = BorderSide(color: c.border);
  final menuStyle = MenuStyle(
    backgroundColor: WidgetStatePropertyAll(c.surface2),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    side: WidgetStatePropertyAll<BorderSide?>(popupSide),
    shape: WidgetStatePropertyAll(popupShape),
    elevation: const WidgetStatePropertyAll(0),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(vertical: WeSizes.unit / 2),
    ),
  );
  // Material 3 buttons tint keyboard focus at 10%, which is easy to miss on
  // the dark surfaces. Focus uses the accent at the same strength as the
  // `focusColor` of InkWell surfaces; hover and press keep a neutral tint.
  final buttonOverlay = WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.focused)) {
      return c.accent.withValues(alpha: .28);
    }
    if (states.contains(WidgetState.pressed)) {
      return c.text.withValues(alpha: .10);
    }
    if (states.contains(WidgetState.hovered)) {
      return c.text.withValues(alpha: .06);
    }
    return null;
  });
  // Filled controls tint away from their label color, so hover, focus, and
  // press stay visible without losing contrast: lighter under the dark label of
  // the dark palette, darker under the light label of the light one.
  final filledTint = dark ? Colors.white : Colors.black;
  final filledOverlay = WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.focused)) {
      return filledTint.withValues(alpha: .28);
    }
    if (states.contains(WidgetState.pressed)) {
      return filledTint.withValues(alpha: .16);
    }
    if (states.contains(WidgetState.hovered)) {
      return filledTint.withValues(alpha: .10);
    }
    return null;
  });
  // The 2 px outline of keyboard focus. A control filled with the accent is
  // ringed in the text color, outside its edge, because an accent line would
  // disappear into the fill.
  final ring = BorderSide(color: c.accent, width: 2);
  final filledRing = BorderSide(
    color: c.text,
    width: 2,
    strokeAlign: BorderSide.strokeAlignOutside,
  );
  WidgetStateProperty<BorderSide?> focusSide(
    BorderSide focused, [
    BorderSide? rest,
  ]) => WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.focused) ? focused : rest,
  );
  // A selected chip is filled with the accent. Its color covers the states
  // itself because Material drops the hover ink of a chip with a custom color.
  final chipColor = WidgetStateProperty.resolveWith<Color?>((states) {
    final disabled = states.contains(WidgetState.disabled);
    if (states.contains(WidgetState.selected)) {
      if (disabled) return c.text.withValues(alpha: .12);
      final overlay = filledOverlay.resolve(states);
      return overlay == null ? c.accent : Color.alphaBlend(overlay, c.accent);
    }
    if (!disabled && states.contains(WidgetState.hovered)) {
      return c.text.withValues(alpha: .06);
    }
    return null;
  });
  final chipLabel = WidgetStateColor.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return c.text;
    return states.contains(WidgetState.selected) ? c.onAccent : c.muted;
  });
  return base.copyWith(
    textTheme: text,
    dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape.copyWith(side: BorderSide(color: c.border)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WeSizes.radius),
        side: popupSide,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surface2,
      contentTextStyle: text.bodyMedium,
      actionTextColor: c.accentHover,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: popupShape,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.surface2,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: text.bodySmall,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface2,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: popupShape,
      textStyle: text.bodyMedium,
    ),
    menuTheme: MenuThemeData(style: menuStyle),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: menuStyle,
      inputDecorationTheme: _inputDecoration(c),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(8),
      radius: const Radius.circular(4),
      crossAxisMargin: 2,
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.dragged)
            ? c.muted
            : c.border,
      ),
      trackColor: const WidgetStatePropertyAll(Colors.transparent),
      trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionColor: c.accent.withValues(alpha: .35),
      selectionHandleColor: c.accent,
    ),
    inputDecorationTheme: _inputDecoration(c),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : c.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.accent : c.surface2,
      ),
      // A focused switch that is on has an accent track: its outline is the
      // text color.
      trackOutlineColor: WidgetStateProperty.resolveWith((s) {
        final selected = s.contains(WidgetState.selected);
        if (s.contains(WidgetState.focused)) {
          return selected ? c.text : c.accent;
        }
        return selected ? c.accent : c.border;
      }),
      trackOutlineWidth: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.focused) ? 2 : null,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: BorderSide(color: c.border),
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.accent : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(c.onAccent),
    ),
    chipTheme: ChipThemeData(
      color: chipColor,
      checkmarkColor: c.onAccent,
      // Never null: Material cannot interpolate two themes whose state sides
      // resolve to nothing. The resting sides are the Material 3 ones.
      side: WidgetStateBorderSide.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        if (states.contains(WidgetState.focused)) {
          return selected ? filledRing : ring;
        }
        return BorderSide(color: selected ? Colors.transparent : c.border);
      }),
      labelStyle: text.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: chipLabel,
      ),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.accent : c.border,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.accent,
      inactiveTrackColor: c.border,
      thumbColor: c.accentHover,
      overlayColor: c.accent.withValues(alpha: .14),
      trackHeight: 4,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.surface2,
      circularTrackColor: c.surface2,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        overlayColor: buttonOverlay,
        side: focusSide(ring),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? c.muted.withValues(alpha: .5)
              : s.contains(WidgetState.hovered)
              ? c.text
              : c.muted,
        ),
      ),
    ),
    listTileTheme: ListTileThemeData(
      textColor: c.text,
      iconColor: c.muted,
      selectedColor: c.accentHover,
      selectedTileColor: c.accent.withValues(alpha: .14),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        overlayColor: buttonOverlay,
        // Material draws one outline for the whole group, so the focused
        // segment is also underlined.
        side: focusSide(ring, BorderSide(color: c.border)),
        textStyle: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? text.labelLarge?.copyWith(
                  decoration: TextDecoration.underline,
                  decorationThickness: 2,
                )
              : text.labelLarge,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? c.accent.withValues(alpha: .18)
              : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accentHover : c.text,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: popupShape)
          .copyWith(overlayColor: filledOverlay, side: focusSide(filledRing)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style:
          OutlinedButton.styleFrom(
            foregroundColor: c.text,
            shape: popupShape,
          ).copyWith(
            overlayColor: buttonOverlay,
            side: focusSide(ring, BorderSide(color: c.border)),
          ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accentHover,
        shape: popupShape,
      ).copyWith(overlayColor: buttonOverlay, side: focusSide(ring)),
    ),
  );
}

/// The type scale of the app: Inter, mapped to the Material roles. Widgets ask
/// for a role (`Theme.of(context).textTheme.bodySmall`) and vary it with
/// `copyWith(color: ...)`; no widget picks a font size. Every role keeps the
/// primary text color; muted text is a `copyWith` at the call site.
///
/// | Role | Size | Weight | Use |
/// |---|---|---|---|
/// | `displaySmall` | 40 | 600 | placeholder initial of an effect |
/// | `headlineSmall` | 28 | 600 | hero readings |
/// | `titleLarge` | 18 | 600 | page headings, dialog titles |
/// | `titleMedium` | 15 | 600 | card titles, row titles |
/// | `titleSmall` | 13.5 | 600 | nested section titles |
/// | `bodyLarge` | 14 | 400 | values and emphasized body |
/// | `bodyMedium` | 13 | 400 | default body |
/// | `bodySmall` | 12.5 | 400 | secondary and muted prose |
/// | `labelMedium` | 12 | 500 | labels and pills |
/// | `labelSmall` | 11 | 400 | captions |
TextTheme _textTheme(TextTheme base, LumiventColors c) {
  TextStyle style(double size, FontWeight weight) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    height: 1.4,
    letterSpacing: 0,
    color: c.text,
  );
  return base
      .copyWith(
        displaySmall: style(40, FontWeight.w600),
        headlineSmall: style(28, FontWeight.w600),
        titleLarge: style(18, FontWeight.w600),
        titleMedium: style(15, FontWeight.w600),
        titleSmall: style(13.5, FontWeight.w600),
        bodyLarge: style(14, FontWeight.w400),
        bodyMedium: style(13, FontWeight.w400),
        bodySmall: style(12.5, FontWeight.w400),
        labelMedium: style(12, FontWeight.w500),
        labelSmall: style(11, FontWeight.w400),
      )
      .apply(bodyColor: c.text, displayColor: c.text);
}

InputDecorationThemeData _inputDecoration(LumiventColors c) =>
    InputDecorationThemeData(
      filled: true,
      fillColor: c.surface2,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      hintStyle: TextStyle(color: c.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c.accent),
      ),
    );
