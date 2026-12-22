import 'package:material_ui/material_ui.dart';

/// Semantic colors of the interface, provided by the theme.
///
/// A widget asks for a role (`surface`, `danger`) instead of naming a shade, so
/// the dark and light palettes share one widget tree: `buildTheme` installs the
/// palette as a [ThemeExtension] and widgets read it with `context.colors`.
///
/// The canvas tokens are the deliberate exception: the LED preview shows
/// emitted light, so it stays dark in both palettes.
@immutable
class LumiventColors extends ThemeExtension<LumiventColors> {
  const LumiventColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentHover,
    required this.onAccent,
    required this.brandEnd,
    required this.ok,
    required this.warn,
    required this.danger,
    required this.canvasBg,
    required this.canvasScrim,
    required this.canvasSelectionOutline,
    required this.canvasSelection,
  });

  /// Window background, behind every surface.
  final Color bg;

  /// Cards, sidebar, and top bar.
  final Color surface;

  /// Raised content inside a surface: tooltips, menus, the second level.
  final Color surface2;

  /// Hairlines between surfaces.
  final Color border;

  /// Primary text.
  final Color text;

  /// Secondary text, inactive icons, and disabled labels.
  final Color muted;

  /// Interactive accent: selection, focus, and primary actions.
  final Color accent;

  /// Accent on hover and on selected labels.
  final Color accentHover;

  /// Content on a filled [accent] or [accentHover]: labels, icons, checkmarks.
  final Color onAccent;

  /// End of the brand mark gradient. Decorative, not a state color.
  final Color brandEnd;

  /// Device, sensor, and command health.
  final Color ok;
  final Color warn;
  final Color danger;

  /// Preview of emitted light: black in both palettes.
  final Color canvasBg;

  /// Dimming over the canvas outside the selected section.
  final Color canvasScrim;

  /// Outline of a canvas element that is not selected.
  final Color canvasSelectionOutline;

  /// Accent of the selected canvas element and its resize handle.
  final Color canvasSelection;

  /// The default palette: a dark tool with a blue accent.
  static const dark = LumiventColors(
    bg: Color(0xFF0D0F13),
    surface: Color(0xFF151920),
    surface2: Color(0xFF1C212A),
    border: Color(0xFF262C36),
    text: Color(0xFFE7EAF0),
    muted: Color(0xFF8B94A7),
    accent: Color(0xFF5B8CFF),
    accentHover: Color(0xFF7AA2FF),
    onAccent: Color(0xFF0D0F13),
    brandEnd: Color(0xFF5B3CFF),
    ok: Color(0xFF34D399),
    warn: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    canvasBg: Color(0xFF07080B),
    canvasScrim: Color(0x99000000),
    canvasSelectionOutline: Color(0x55FFFFFF),
    canvasSelection: Color(0xFF7AA2FF),
  );

  /// The light palette: same roles and hierarchy, darker accents so text keeps
  /// its contrast on white.
  static const light = LumiventColors(
    bg: Color(0xFFF4F6FA),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFEEF2F8),
    border: Color(0xFFD4DAE4),
    text: Color(0xFF14181F),
    muted: Color(0xFF59637A),
    accent: Color(0xFF2E5FE0),
    accentHover: Color(0xFF1F4BC4),
    onAccent: Color(0xFFFFFFFF),
    brandEnd: Color(0xFF4B2FE0),
    ok: Color(0xFF0B7A55),
    warn: Color(0xFF946200),
    danger: Color(0xFFC03434),
    canvasBg: Color(0xFF07080B),
    canvasScrim: Color(0x99000000),
    canvasSelectionOutline: Color(0x55FFFFFF),
    canvasSelection: Color(0xFF7AA2FF),
  );

  static LumiventColors of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  @override
  LumiventColors copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? border,
    Color? text,
    Color? muted,
    Color? accent,
    Color? accentHover,
    Color? onAccent,
    Color? brandEnd,
    Color? ok,
    Color? warn,
    Color? danger,
    Color? canvasBg,
    Color? canvasScrim,
    Color? canvasSelectionOutline,
    Color? canvasSelection,
  }) => LumiventColors(
    bg: bg ?? this.bg,
    surface: surface ?? this.surface,
    surface2: surface2 ?? this.surface2,
    border: border ?? this.border,
    text: text ?? this.text,
    muted: muted ?? this.muted,
    accent: accent ?? this.accent,
    accentHover: accentHover ?? this.accentHover,
    onAccent: onAccent ?? this.onAccent,
    brandEnd: brandEnd ?? this.brandEnd,
    ok: ok ?? this.ok,
    warn: warn ?? this.warn,
    danger: danger ?? this.danger,
    canvasBg: canvasBg ?? this.canvasBg,
    canvasScrim: canvasScrim ?? this.canvasScrim,
    canvasSelectionOutline:
        canvasSelectionOutline ?? this.canvasSelectionOutline,
    canvasSelection: canvasSelection ?? this.canvasSelection,
  );

  @override
  LumiventColors lerp(ThemeExtension<LumiventColors>? other, double t) {
    if (other is! LumiventColors) return this;
    return LumiventColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      brandEnd: Color.lerp(brandEnd, other.brandEnd, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      canvasBg: Color.lerp(canvasBg, other.canvasBg, t)!,
      canvasScrim: Color.lerp(canvasScrim, other.canvasScrim, t)!,
      canvasSelectionOutline: Color.lerp(
        canvasSelectionOutline,
        other.canvasSelectionOutline,
        t,
      )!,
      canvasSelection: Color.lerp(canvasSelection, other.canvasSelection, t)!,
    );
  }
}

extension LumiventColorsContext on BuildContext {
  /// The palette installed by `buildTheme`; a bare `MaterialApp` in a test or
  /// a host theme without the extension gets the default (dark) palette.
  LumiventColors get colors =>
      Theme.of(this).extension<LumiventColors>() ?? LumiventColors.dark;
}
