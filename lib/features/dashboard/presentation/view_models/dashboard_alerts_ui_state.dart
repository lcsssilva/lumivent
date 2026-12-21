import 'package:flutter/foundation.dart';

import '../../../alerts/alerts.dart' show Alert;
import '../../../../core/ui/status_tone.dart';

/// Alerts summary of the dashboard: whether alerts are watched and the active
/// alerts, most severe first.
class DashboardAlertsUiState {
  const DashboardAlertsUiState({required this.enabled, this.alerts = const []});

  /// The master switch is on; when off no alert is judged.
  final bool enabled;

  /// The active alerts, most severe first.
  final List<Alert> alerts;

  int get count => alerts.length;
  bool get hasAlerts => alerts.isNotEmpty;

  StatusTone get tone => !enabled
      ? StatusTone.neutral
      : hasAlerts
      ? StatusTone.danger
      : StatusTone.ok;

  /// The alerts the card lists, capped at [maxListed].
  static const maxListed = 3;
  List<Alert> get listed =>
      alerts.length <= maxListed ? alerts : alerts.sublist(0, maxListed);

  /// How many active alerts do not fit in the card.
  int get hidden => count - listed.length;

  @override
  bool operator ==(Object other) =>
      other is DashboardAlertsUiState &&
      other.enabled == enabled &&
      listEquals(other.alerts, alerts);

  @override
  int get hashCode => Object.hash(enabled, Object.hashAll(alerts));
}
