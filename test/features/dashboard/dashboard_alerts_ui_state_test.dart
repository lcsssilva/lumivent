import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/alerts/domain/alert_kind.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_alerts_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_tone.dart';

import '../../support/sample_alert.dart';

void main() {
  test('tone follows off, no alerts, and active alerts', () {
    expect(
      const DashboardAlertsUiState(enabled: false).tone,
      DashboardTone.muted,
    );
    expect(
      const DashboardAlertsUiState(enabled: true).tone,
      DashboardTone.normal,
    );
    expect(
      DashboardAlertsUiState(
        enabled: true,
        alerts: [sampleAlert(AlertKind.telemetryStalled)],
      ).tone,
      DashboardTone.danger,
    );
  });

  test('listed alerts are capped and the rest are counted as hidden', () {
    final three = DashboardAlertsUiState(
      enabled: true,
      alerts: [
        sampleAlert(AlertKind.cpuTemperature),
        sampleAlert(AlertKind.ssdHealthCaution),
        sampleAlert(AlertKind.telemetryStalled),
      ],
    );
    expect(three.listed, hasLength(DashboardAlertsUiState.maxListed));
    expect(three.hidden, 0);
    expect(three.count, 3);
    expect(three.hasAlerts, isTrue);

    final five = DashboardAlertsUiState(
      enabled: true,
      alerts: [
        sampleAlert(AlertKind.cpuTemperature),
        sampleAlert(AlertKind.gpuTemperature),
        sampleAlert(AlertKind.pumpStopped),
        sampleAlert(AlertKind.ssdHealthCaution),
        sampleAlert(AlertKind.telemetryStalled),
      ],
    );
    expect(five.listed, five.alerts.take(3));
    expect(five.hidden, 2);
    expect(five.count, 5);
  });

  test('equality compares enabled and the alert list contents', () {
    const enabled = DashboardAlertsUiState(enabled: true);
    expect(enabled, const DashboardAlertsUiState(enabled: true));
    expect(enabled, isNot(const DashboardAlertsUiState(enabled: false)));
    expect(
      DashboardAlertsUiState(
        enabled: true,
        alerts: [sampleAlert(AlertKind.cpuTemperature)],
      ),
      isNot(const DashboardAlertsUiState(enabled: true)),
    );
    expect(
      DashboardAlertsUiState(
        enabled: true,
        alerts: [sampleAlert(AlertKind.cpuTemperature)],
      ),
      DashboardAlertsUiState(
        enabled: true,
        alerts: [sampleAlert(AlertKind.cpuTemperature)],
      ),
    );
  });
}
