import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/setting_row.dart';
import '../../../../core/ui/we_card.dart';
import '../../domain/fan_group.dart';
import '../../domain/fan_response.dart';
import '../fans_labels.dart';
import '../view_models/fans_ui_state.dart';
import 'fan_source_picker.dart';

/// Card with the group options: start/stop, temperature source, response.
/// The controls are off while [enabled] is false.
class FanGroupOptionsCard extends StatelessWidget {
  const FanGroupOptionsCard({
    super.key,
    required this.ui,
    required this.enabled,
    required this.onStartStop,
    required this.onSource,
    required this.onResponse,
  });

  final FansUiState ui;
  final bool enabled;
  final ValueChanged<bool> onStartStop;
  final ValueChanged<FanTempSource> onSource;
  final ValueChanged<FanResponse> onResponse;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final f = strings.fans;
    final group = ui.group;
    return WeCard(
      title: f.groupOptions,
      child: Column(
        children: [
          SettingRow(
            title: f.startStop,
            subtitle: Text(f.startStopHint),
            control: Switch(
              key: const ValueKey('opt-startstop'),
              value: group.startStop,
              onChanged: enabled ? onStartStop : null,
            ),
          ),
          const Divider(),
          SettingRow(
            title: f.temperatureSource,
            subtitle: Text(f.temperatureSourceHint),
            control: FanSourcePicker(
              key: const ValueKey('opt-source'),
              selected: group.source,
              stale: ui.stale,
              options: [
                for (final s in ui.sourceOptions)
                  (
                    source: s,
                    label: fanSourceMenuLabel(strings, s),
                    value: ui.sourceValueText(s, strings),
                    warn: ui.sourceFlagged(s),
                  ),
              ],
              onChanged: enabled ? onSource : null,
            ),
          ),
          const Divider(),
          SettingRow(
            title: f.temperatureResponse,
            subtitle: Text(fanResponseHint(strings, group.response)),
            control: SegmentedButton<FanResponse>(
              key: const ValueKey('opt-response'),
              showSelectedIcon: false,
              segments: [
                for (final r in FanResponse.values)
                  ButtonSegment(
                    value: r,
                    label: Text(fanResponseLabel(strings, r)),
                  ),
              ],
              selected: {group.response},
              onSelectionChanged: enabled ? (r) => onResponse(r.first) : null,
            ),
          ),
        ],
      ),
    );
  }
}
