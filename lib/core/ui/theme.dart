import 'package:material_ui/material_ui.dart';

import 'we_colors.dart';
import 'we_sizes.dart';

/// Builds the single theme of the app.
///
/// The interface is a desktop tool: no tap ripples, visible scrollbars, hover
/// feedback on every clickable surface, and an accent focus ring, so the
/// keyboard and the mouse behave like the rest of the Linux desktop.
ThemeData buildTheme() {
  final scheme = ColorScheme.dark(
    primary: WeColors.accent,
    onPrimary: Colors.white,
    secondary: WeColors.accentHover,
    onSecondary: Colors.white,
    surface: WeColors.surface,
    onSurface: WeColors.text,
    onSurfaceVariant: WeColors.muted,
    surfaceContainerLowest: WeColors.bg,
    surfaceContainerLow: WeColors.surface,
    surfaceContainer: WeColors.surface,
    surfaceContainerHigh: WeColors.surface2,
    surfaceContainerHighest: WeColors.surface2,
    outline: WeColors.border,
    outlineVariant: WeColors.border,
    error: WeColors.danger,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: WeColors.bg,
    canvasColor: WeColors.surface,
    dividerColor: WeColors.border,
    hoverColor: Colors.white.withValues(alpha: .04),
    highlightColor: Colors.white.withValues(alpha: .06),
    focusColor: WeColors.accent.withValues(alpha: .28),
    splashFactory: NoSplash.splashFactory,
    visualDensity: VisualDensity.standard,
  );
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(WeSizes.radius),
  );
  final popupShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  final popupSide = const BorderSide(color: WeColors.border);
  final menuStyle = MenuStyle(
    backgroundColor: const WidgetStatePropertyAll(WeColors.surface2),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    side: WidgetStatePropertyAll<BorderSide?>(popupSide),
    shape: WidgetStatePropertyAll(popupShape),
    elevation: const WidgetStatePropertyAll(0),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(vertical: WeSizes.unit / 2),
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: WeColors.text,
      displayColor: WeColors.text,
    ),
    dividerTheme: const DividerThemeData(
      color: WeColors.border,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: WeColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape.copyWith(side: const BorderSide(color: WeColors.border)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: WeColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WeSizes.radius),
        side: popupSide,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: WeColors.surface2,
      contentTextStyle: const TextStyle(color: WeColors.text, fontSize: 13),
      actionTextColor: WeColors.accentHover,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: popupShape,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: WeColors.surface2,
        border: Border.all(color: WeColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(color: WeColors.text, fontSize: 12),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: WeColors.surface2,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: popupShape,
      textStyle: const TextStyle(color: WeColors.text, fontSize: 13),
    ),
    menuTheme: MenuThemeData(style: menuStyle),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: menuStyle,
      inputDecorationTheme: _inputDecoration(),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(8),
      radius: const Radius.circular(4),
      crossAxisMargin: 2,
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.dragged)
            ? WeColors.muted
            : WeColors.border,
      ),
      trackColor: const WidgetStatePropertyAll(Colors.transparent),
      trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: WeColors.accent,
      selectionColor: WeColors.accent.withValues(alpha: .35),
      selectionHandleColor: WeColors.accent,
    ),
    inputDecorationTheme: _inputDecoration(),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : WeColors.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? WeColors.accent
            : WeColors.surface2,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? WeColors.accent
            : WeColors.border,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: const BorderSide(color: WeColors.border),
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? WeColors.accent
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(Colors.white),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? WeColors.accent
            : WeColors.border,
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: WeColors.accent,
      inactiveTrackColor: WeColors.border,
      thumbColor: WeColors.accentHover,
      overlayColor: Color(0x245B8CFF),
      trackHeight: 4,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: WeColors.accent,
      linearTrackColor: WeColors.surface2,
      circularTrackColor: WeColors.surface2,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? WeColors.muted.withValues(alpha: .5)
              : s.contains(WidgetState.hovered)
              ? WeColors.text
              : WeColors.muted,
        ),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      textColor: WeColors.text,
      iconColor: WeColors.muted,
      selectedColor: WeColors.accentHover,
      selectedTileColor: Color(0x245B8CFF),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: const WidgetStatePropertyAll(BorderSide(color: WeColors.border)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? WeColors.accent.withValues(alpha: .18)
              : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? WeColors.accentHover
              : WeColors.text,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: popupShape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: WeColors.text,
        side: const BorderSide(color: WeColors.border),
        shape: popupShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: WeColors.accentHover,
        shape: popupShape,
      ),
    ),
  );
}

InputDecorationThemeData _inputDecoration() => InputDecorationThemeData(
  filled: true,
  fillColor: WeColors.surface2,
  isDense: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
  hintStyle: const TextStyle(color: WeColors.muted),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: WeColors.border),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: WeColors.border),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: WeColors.accent),
  ),
);
