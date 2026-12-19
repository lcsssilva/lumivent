import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../domain/fan_curve.dart';
import '../../domain/fan_point.dart';
import '../../domain/fan_presets.dart';
import '../../domain/fan_group_config.dart';
import 'fan_curve_live.dart';
import 'fan_curve_plot.dart';
import 'fan_curve_painter.dart';

part 'fan_curve_editor_state.dart';

/// Curve editor: X = 0–100 °C, Y = 0–100% (secondary axis in RPM).
///
/// Dragging moves a point (X stays between its neighbors), double-clicking empty
/// space adds a point, and right-clicking a point removes it. Fixed mode only
/// allows vertical dragging of its single point.
class FanCurveEditor extends StatefulWidget {
  const FanCurveEditor({
    super.key,
    required this.group,
    required this.live,
    required this.onChanged,
    required this.onCommit,
    this.height = 320,
    this.enabled = true,
  });

  final FanGroupConfig group;
  final FanCurveLive live;

  /// Called for every point change (while dragging, without saving).
  final ValueChanged<FanGroupConfig> onChanged;

  /// End of an edit: save now.
  final VoidCallback onCommit;
  final double height;

  /// Off while the hub is unusable: the curve is drawn but cannot be edited.
  final bool enabled;

  @override
  State<FanCurveEditor> createState() => _FanCurveEditorState();
}
