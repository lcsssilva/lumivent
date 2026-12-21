import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/setting_row.dart';
import '../../../../core/ui/we_card.dart';
import '../../../preferences/preferences.dart' show TemperatureUnit;
import '../../domain/alert_kind.dart';
import '../../domain/alerts_config.dart';
import 'alert_threshold_row.dart';

/// Settings of the alerts: master and notification switches, the three
/// temperature limits, and the grouped switches.
class AlertsSettingsCard extends StatelessWidget {
  const AlertsSettingsCard({
    super.key,
    required this.config,
    required this.unit,
    required this.onEnabled,
    required this.onNotifications,
    required this.onThresholdEnabled,
    required this.onThresholdStep,
    required this.onFanAlerts,
    required this.onDeviceAlerts,
    required this.onSsdHealthAlerts,
  });

  final AlertsConfig config;
  final TemperatureUnit unit;
  final ValueChanged<bool> onEnabled;
  final ValueChanged<bool> onNotifications;
  final void Function(AlertKind kind, bool enabled) onThresholdEnabled;
  final void Function(AlertKind kind, int steps) onThresholdStep;
  final ValueChanged<bool> onFanAlerts;
  final ValueChanged<bool> onDeviceAlerts;
  final ValueChanged<bool> onSsdHealthAlerts;

  @override
  Widget build(BuildContext context) {
    final s = context.strings.alerts;
    const divider = Divider(height: 16);
    Widget limit(String title, AlertKind kind) => AlertThresholdRow(
      key: ValueKey('limit-${kind.name}'),
      title: title,
      threshold: config.thresholdOf(kind),
      unit: unit,
      onEnabled: (v) => onThresholdEnabled(kind, v),
      onStep: (n) => onThresholdStep(kind, n),
    );
    Widget toggle(
      String key,
      String title,
      String hint,
      bool value,
      onChanged,
    ) => SettingRow(
      title: title,
      subtitle: Text(hint),
      control: Switch(key: ValueKey(key), value: value, onChanged: onChanged),
    );
    return WeCard(
      title: s.settingsTitle,
      child: Column(
        children: [
          toggle(
            'alerts-enabled',
            s.enabled,
            s.enabledHint,
            config.enabled,
            onEnabled,
          ),
          divider,
          toggle(
            'alerts-notifications',
            s.notifications,
            s.notificationsHint,
            config.notifications,
            onNotifications,
          ),
          divider,
          limit(s.cpuLimit, AlertKind.cpuTemperature),
          limit(s.gpuLimit, AlertKind.gpuTemperature),
          limit(s.ssdLimit, AlertKind.ssdTemperature),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              s.limitHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.colors.muted),
            ),
          ),
          divider,
          toggle(
            'alerts-fans',
            s.fanAlerts,
            s.fanAlertsHint,
            config.fanAlerts,
            onFanAlerts,
          ),
          divider,
          toggle(
            'alerts-devices',
            s.deviceAlerts,
            s.deviceAlertsHint,
            config.deviceAlerts,
            onDeviceAlerts,
          ),
          divider,
          toggle(
            'alerts-ssd-health',
            s.ssdHealthAlerts,
            s.ssdHealthAlertsHint,
            config.ssdHealthAlerts,
            onSsdHealthAlerts,
          ),
        ],
      ),
    );
  }
}
