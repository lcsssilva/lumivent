import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../monitoring/monitoring.dart' show fromUnit, toUnit;
import '../../../preferences/preferences.dart' show preferencesProvider;
import '../../application/alerts_notifier.dart';
import '../../domain/alert_kind.dart';
import '../../domain/alerts_config.dart';
import 'alerts_ui_state.dart';

/// Presentation state and actions of the Alerts screen. The settings are
/// edited through the application notifier, which saves them and applies them
/// at once.
class AlertsViewModel extends Notifier<AlertsUiState> {
  @override
  AlertsUiState build() {
    final alerts = ref.watch(alertsProvider);
    return AlertsUiState(
      config: alerts.config,
      active: alerts.active,
      history: alerts.history,
      unit: ref.watch(preferencesProvider.select((p) => p.temperatureUnit)),
    );
  }

  void _change(AlertsConfig Function(AlertsConfig) f) =>
      ref.read(alertsProvider.notifier).change(f);

  void setEnabled(bool value) => _change((c) => c.copyWith(enabled: value));

  void setNotifications(bool value) =>
      _change((c) => c.copyWith(notifications: value));

  void setFanAlerts(bool value) => _change((c) => c.copyWith(fanAlerts: value));

  void setDeviceAlerts(bool value) =>
      _change((c) => c.copyWith(deviceAlerts: value));

  void setSsdHealthAlerts(bool value) =>
      _change((c) => c.copyWith(ssdHealthAlerts: value));

  void setThresholdEnabled(AlertKind kind, bool value) =>
      _change((c) => c.withThreshold(kind, enabled: value));

  /// Moves a limit by [steps] whole degrees of the user's unit (the value the
  /// screen shows), clamped to the allowed range.
  void stepThreshold(AlertKind kind, int steps) => _change((c) {
    final unit = state.unit;
    final shown = toUnit(c.thresholdOf(kind).celsius, unit).round() + steps;
    return c.withThreshold(kind, celsius: fromUnit(shown.toDouble(), unit));
  });
}

final alertsViewModelProvider =
    NotifierProvider.autoDispose<AlertsViewModel, AlertsUiState>(
      AlertsViewModel.new,
    );
