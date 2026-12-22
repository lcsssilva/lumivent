import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../monitoring/monitoring.dart' show formatTemp;
import '../../domain/fan_group_config.dart';
import '../../domain/fan_curve.dart';
import '../../domain/fan_curve_edits.dart';
import '../../domain/fan_presets.dart';
import '../fans_labels.dart';
import '../view_models/fans_ui_state.dart';
import 'fan_curve_editor.dart';
import 'fan_curve_live.dart';
import 'fan_fixed_speed_slider.dart';

/// Card with the speed curve: preset chips, editor, and drag hint. The
/// controls are off while [enabled] is false; the curve stays visible.
class FanSpeedCurveCard extends StatelessWidget {
  const FanSpeedCurveCard({
    super.key,
    required this.ui,
    required this.enabled,
    required this.onPreset,
    required this.onCurveChanged,
    required this.onCurveCommit,
  });

  final FansUiState ui;
  final bool enabled;
  final ValueChanged<FanPreset> onPreset;
  final ValueChanged<FanGroupConfig> onCurveChanged;
  final VoidCallback onCurveCommit;

  /// Chart caption: source, temperature, and the raw reading when it differs
  /// from the filtered one. `null` without a temperature.
  String? _tempLabel(AppStrings strings) {
    final temp = ui.temperature;
    if (temp == null) return null;
    final unit = ui.temperatureUnit;
    final now = ui.showsRawTemperature
        ? ' ${strings.fans.nowTemperature(formatTemp(ui.rawTemperature, unit))}'
        : '';
    return '${fanSourceLabel(strings, ui.group.source)} '
        '${formatTemp(temp, unit)}$now';
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final f = strings.fans;
    final group = ui.group;
    return WeCard(
      title: f.speedCurve,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in FanPreset.values)
                ChoiceChip(
                  key: ValueKey('preset-${p.name}'),
                  label: Text(fanPresetLabel(strings, p)),
                  selected: group.preset == p,
                  showCheckmark: false,
                  onSelected: enabled ? (_) => onPreset(p) : null,
                ),
            ],
          ),
          const SizedBox(height: WeSizes.unit * 2),
          FanCurveEditor(
            key: const ValueKey('fan-curve-editor'),
            group: group,
            enabled: enabled,
            live: FanCurveLive(
              temp: ui.temperature,
              rpm: ui.rpm,
              duty: ui.groupStatus?.duty,
              tempLabel: _tempLabel(strings),
              trace: ui.trace,
              stale: ui.stale,
            ),
            onChanged: onCurveChanged,
            onCommit: onCurveCommit,
          ),
          const SizedBox(height: WeSizes.unit),
          if (group.preset == FanPreset.fixed)
            FanFixedSpeedSlider(
              key: const ValueKey('fixed-speed'),
              label: f.fixedSpeed,
              percent: group.fixedPercent,
              onChanged: enabled
                  ? (v) => onCurveChanged(group.movePoint(0, percent: v))
                  : null,
              onChangeEnd: onCurveCommit,
            ),
          for (final hint in [
            group.preset == FanPreset.fixed
                ? f.dragFixedHint
                : f.dragHint(FanPresets.maxPoints),
            group.preset == FanPreset.fixed
                ? f.fixedKeyboardHint
                : f.curveKeyboardHint,
          ])
            Text(
              hint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.colors.muted),
            ),
        ],
      ),
    );
  }
}
