import 'package:flutter/foundation.dart';

import '../../../alerts/alerts.dart' show AlertKind;
import 'dashboard_tone.dart';

/// Alerts summary of the dashboard: whether alerts are watched and the active
/// kinds, most severe first.
class DashboardAlertsUiState {
  const DashboardAlertsUiState({required this.enabled, this.alerts = const []});

  /// The master switch is on; when off no alert is judged.
  final bool enabled;

  /// Kinds of the active alerts, most severe first.
  final List<AlertKind> alerts;

  int get count => alerts.length;
  bool get hasAlerts => alerts.isNotEmpty;

  DashboardTone get tone => !enabled
      ? DashboardTone.muted
      : hasAlerts
      ? DashboardTone.danger
      : DashboardTone.normal;

  /// The kinds the card lists, capped at [maxListed].
  static const maxListed = 3;
  List<AlertKind> get listed =>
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
