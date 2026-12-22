// Center column: 320×200 canvas with the effect preview behind and each
// canvas/fixed device drawn with its real LEDs. The GPU has no LEDs: its
// rectangle is drawn as the area whose average color it shows. Drag moves, the
// corner handle resizes. With the canvas focused, arrows move the selected
// device (Shift: 10 units) and Ctrl+arrows resize it.
//
// Devices in Hardware mode (or turned off) are not drawn: their LEDs are
// driven by the device itself, so there is nothing meaningful to preview.

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/canvas/led_layout.dart';
import '../../domain/canvas/canvas_rect.dart';
import '../../domain/canvas/canvas_rect_edits.dart';
import '../../domain/light_device.dart';
import '../../domain/canvas/effect_frame.dart';
import '../../domain/config/lighting_config.dart';
import '../on_canvas.dart';
import 'led_canvas_painter.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';

part 'led_canvas_state.dart';

const _handlePx = 14.0;

class LedCanvas extends StatefulWidget {
  const LedCanvas({
    super.key,
    required this.config,
    required this.time,
    required this.selected,
    required this.onSelect,
    required this.onPlace,
    this.frame,
  });
  final LightingConfig config;

  /// Effect clock in seconds, updated by the page ticker (~30 fps).
  final ValueListenable<double> time;
  final LightDeviceId? selected;
  final ValueChanged<LightDeviceId?> onSelect;
  final void Function(LightDeviceId id, CanvasRect rect) onPlace;

  /// Last frame of the installed HTML effect, when one is running.
  final ValueListenable<EffectFrame?>? frame;

  @override
  State<LedCanvas> createState() => _LedCanvasState();
}
