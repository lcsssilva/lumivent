import 'package:material_ui/material_ui.dart';

/// Design tokens of the interface.
///
/// Each token names a role, not a shade: widgets ask for `surface` or
/// `danger`, never for a specific blue. The palette is dark only; a light
/// palette needs every presentation reference migrated to a theme extension
/// first (see `guide/architecture/design-system.md`).
abstract final class WeColors {
  /// Window background, behind every surface.
  static const bg = Color(0xFF0D0F13);

  /// Cards, sidebar, and top bar.
  static const surface = Color(0xFF151920);

  /// Raised content inside a surface: tooltips, menus, the second level.
  static const surface2 = Color(0xFF1C212A);

  /// Hairlines between surfaces.
  static const border = Color(0xFF262C36);

  /// Primary text.
  static const text = Color(0xFFE7EAF0);

  /// Secondary text, inactive icons, and disabled labels.
  static const muted = Color(0xFF8B94A7);

  /// Interactive accent: selection, focus, and primary actions.
  static const accent = Color(0xFF5B8CFF);

  /// Accent on hover and on selected labels.
  static const accentHover = Color(0xFF7AA2FF);

  /// End of the brand mark gradient. Decorative, not a state color.
  static const brandEnd = Color(0xFF5B3CFF);

  /// Device, sensor, and command health.
  static const ok = Color(0xFF34D399);
  static const warn = Color(0xFFFBBF24);
  static const danger = Color(0xFFF87171);

  /// Preview of emitted light. Outside the interface palette: the canvas shows
  /// the effect output, so it is black instead of the window background.
  static const canvasBg = Color(0xFF07080B);

  /// Dimming over the canvas outside the selected section.
  static const canvasScrim = Color(0x99000000);

  /// Outline of a canvas element that is not selected.
  static const canvasSelectionOutline = Color(0x55FFFFFF);
}
