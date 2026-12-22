import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/setting_row.dart';
import '../../../monitoring/monitoring.dart' show formatTemp;
import '../../../preferences/preferences.dart' show TemperatureUnit;
import '../../domain/alert_threshold.dart';

/// A temperature limit: an on/off switch and a stepper in the user's unit.
class AlertThresholdRow extends StatelessWidget {
  const AlertThresholdRow({
    super.key,
    required this.title,
    required this.threshold,
    required this.unit,
    required this.onEnabled,
    required this.onStep,
  });

  final String title;
  final AlertThreshold threshold;
  final TemperatureUnit unit;
  final ValueChanged<bool> onEnabled;

  /// Moves the limit by this many whole degrees of [unit].
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final s = context.strings.alerts;
    final enabled = threshold.enabled;
    return SettingRow(
      title: title,
      control: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MergeSemantics(
            child: Semantics(
              label: title,
              child: Switch(value: enabled, onChanged: onEnabled),
            ),
          ),
          IconButton(
            tooltip: s.lowerLimit(title),
            icon: const Icon(Icons.remove),
            onPressed: enabled ? () => onStep(-1) : null,
          ),
          SizedBox(
            width: 64,
            child: Text(
              formatTemp(threshold.celsius, unit),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: s.raiseLimit(title),
            icon: const Icon(Icons.add),
            onPressed: enabled ? () => onStep(1) : null,
          ),
        ],
      ),
    );
  }
}
