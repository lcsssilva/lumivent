import 'package:material_ui/material_ui.dart';

import 'lumivent_colors.dart';

/// Semantic state of a device, sensor, output, or value.
///
/// Each feature maps its own domain states to a tone; the color and the icon
/// of a tone live here once, so the same meaning looks the same everywhere and
/// status never depends on color alone.
enum StatusTone {
  /// Working as expected: connected, live, accepted.
  ok,

  /// Needs attention: reduced availability, no permission, a fallback.
  warn,

  /// A failure the user can act on.
  danger,

  /// Lost during the session: it was connected and went away. Shown as a
  /// warning, unlike a device that was never found ([neutral]).
  disconnected,

  /// Unknown, never found, unsupported, or not current.
  neutral,
}

extension StatusToneUi on StatusTone {
  /// The palette color of the tone. [ok] lets a caller replace the "ok" green
  /// where a card's accent reads better (a chart line, a headline).
  Color color(LumiventColors colors, {Color? ok}) => switch (this) {
    StatusTone.ok => ok ?? colors.ok,
    StatusTone.warn || StatusTone.disconnected => colors.warn,
    StatusTone.danger => colors.danger,
    StatusTone.neutral => colors.muted,
  };

  /// An icon that repeats the tone so color is never the only signal.
  IconData get icon => switch (this) {
    StatusTone.ok => Icons.check_circle_outline,
    StatusTone.warn => Icons.warning_amber_rounded,
    StatusTone.danger => Icons.error_outline,
    StatusTone.disconnected => Icons.link_off,
    StatusTone.neutral => Icons.help_outline,
  };
}
