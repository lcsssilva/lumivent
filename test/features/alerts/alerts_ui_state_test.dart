import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/alerts/domain/alert.dart';
import 'package:lumivent/features/alerts/domain/alert_area.dart';
import 'package:lumivent/features/alerts/domain/alert_key.dart';
import 'package:lumivent/features/alerts/domain/alert_kind.dart';
import 'package:lumivent/features/alerts/domain/alert_record.dart';
import 'package:lumivent/features/alerts/domain/alerts_config.dart';
import 'package:lumivent/features/alerts/presentation/view_models/alerts_ui_state.dart';
import 'package:lumivent/features/preferences/preferences.dart';

Alert _alert(AlertKind kind, {String? subject}) => Alert(
  key: AlertKey(kind, subject),
  severity: AlertKind.values.firstWhere((k) => k == kind).severity,
  area: AlertArea.cpu,
  since: DateTime(2026),
);

void main() {
  test('off follows the master switch', () {
    final on = AlertsUiState(
      config: const AlertsConfig(),
      active: const [],
      history: const [],
      unit: TemperatureUnit.celsius,
    );
    expect(on.off, isFalse);
    final off = AlertsUiState(
      config: const AlertsConfig(enabled: false),
      active: const [],
      history: const [],
      unit: TemperatureUnit.celsius,
    );
    expect(off.off, isTrue);
  });

  test('criticalCount counts only active critical alerts', () {
    final ui = AlertsUiState(
      config: const AlertsConfig(),
      active: [
        _alert(AlertKind.cpuTemperature),
        _alert(AlertKind.fanStopped, subject: '1'),
        _alert(AlertKind.gpuTemperature),
        _alert(AlertKind.ssdTemperature, subject: 'nvme0'),
      ],
      history: [
        AlertRecord(
          alert: _alert(AlertKind.pumpStopped),
          resolvedAt: DateTime(2026, 1, 2),
        ),
      ],
      unit: TemperatureUnit.fahrenheit,
    );
    expect(ui.criticalCount, 2);
    expect(ui.active, hasLength(4));
    expect(ui.history, hasLength(1));
    expect(ui.unit, TemperatureUnit.fahrenheit);
  });

  test('equality compares every field and list contents', () {
    final a = AlertsUiState(
      config: const AlertsConfig(),
      active: [_alert(AlertKind.cpuTemperature)],
      history: const [],
      unit: TemperatureUnit.celsius,
    );
    final b = AlertsUiState(
      config: const AlertsConfig(),
      active: [_alert(AlertKind.cpuTemperature)],
      history: const [],
      unit: TemperatureUnit.celsius,
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(
      a ==
          AlertsUiState(
            config: const AlertsConfig(),
            active: const [],
            history: const [],
            unit: TemperatureUnit.celsius,
          ),
      isFalse,
    );
  });
}
