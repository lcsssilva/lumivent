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
  final scheme = dark
      ? ColorScheme.dark(
          primary: c.accent,
          onPrimary: Colors.white,
          secondary: c.accentHover,
          onSecondary: Colors.white,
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
          onPrimary: Colors.white,
          secondary: c.accentHover,
          onSecondary: Colors.white,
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
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: c.text, displayColor: c.text),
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
      contentTextStyle: TextStyle(color: c.text, fontSize: 13),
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
      textStyle: TextStyle(color: c.text, fontSize: 12),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface2,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: popupShape,
      textStyle: TextStyle(color: c.text, fontSize: 13),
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
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.accent : c.border,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: BorderSide(color: c.border),
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.accent : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(Colors.white),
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
        side: WidgetStatePropertyAll(BorderSide(color: c.border)),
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
      style: FilledButton.styleFrom(shape: popupShape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.text,
        side: BorderSide(color: c.border),
        shape: popupShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accentHover,
        shape: popupShape,
      ),
    ),
  );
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
