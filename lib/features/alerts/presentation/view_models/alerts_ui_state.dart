import 'package:flutter/foundation.dart';

import '../../../preferences/preferences.dart' show TemperatureUnit;
import '../../domain/alert.dart';
import '../../domain/alert_record.dart';
import '../../domain/alert_severity.dart';
import '../../domain/alerts_config.dart';

/// What the Alerts screen shows: the settings, the active alerts, the history
/// of this session, and the unit temperatures are shown in.
@immutable
class AlertsUiState {
  const AlertsUiState({
    required this.config,
    required this.active,
    required this.history,
    required this.unit,
  });

  final AlertsConfig config;
  final List<Alert> active;
  final List<AlertRecord> history;
  final TemperatureUnit unit;

  /// The master switch is off: nothing is being watched.
  bool get off => !config.enabled;

  int get criticalCount =>
      active.where((a) => a.severity == AlertSeverity.critical).length;

  @override
  bool operator ==(Object other) =>
      other is AlertsUiState &&
      other.config == config &&
      listEquals(other.active, active) &&
      listEquals(other.history, history) &&
      other.unit == unit;

  @override
  int get hashCode => Object.hash(
    config,
    Object.hashAll(active),
    Object.hashAll(history),
    unit,
  );
}
