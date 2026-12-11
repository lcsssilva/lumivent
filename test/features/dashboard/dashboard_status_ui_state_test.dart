import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_status_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_tone.dart';

DashboardStatusUiState _status({
  bool hasSample = true,
  bool stale = false,
  bool devicesKnown = true,
  int deviceCount = 4,
  int problemCount = 0,
}) => DashboardStatusUiState(
  hasSample: hasSample,
  stale: stale,
  devicesKnown: devicesKnown,
  deviceCount: deviceCount,
  problemCount: problemCount,
);

void main() {
  test('without a sample the sensors are loading', () {
    final s = _status(hasSample: false);
    expect(s.loading, isTrue);
    expect(s.sensorsTone, DashboardTone.muted);
    expect(s.sensorsText(AppStrings.en), 'Waiting for the first reading…');
  });

  test('live sensors are normal, stale sensors are muted', () {
    expect(_status().sensorsTone, DashboardTone.normal);
    expect(_status().sensorsText(AppStrings.en), 'Live');
    final stale = _status(stale: true);
    expect(stale.sensorsTone, DashboardTone.muted);
    expect(stale.sensorsText(AppStrings.en), 'No updates');
    expect(stale.sensorsText(AppStrings.pt), 'Sem atualização');
  });

  test('devices: detecting, none, all connected, some with problems', () {
    final detecting = _status(devicesKnown: false);
    expect(detecting.devicesText(AppStrings.en), 'Detecting…');
    expect(detecting.devicesTone, DashboardTone.muted);

    final none = _status(deviceCount: 0);
    expect(none.devicesText(AppStrings.en), 'None detected');
    expect(none.devicesTone, DashboardTone.muted);

    final ok = _status();
    expect(ok.devicesText(AppStrings.en), '4 connected');
    expect(ok.devicesTone, DashboardTone.normal);

    final bad = _status(problemCount: 1);
    expect(bad.devicesText(AppStrings.en), '1 of 4 need attention');
    expect(bad.devicesText(AppStrings.pt), '1 de 4 precisam de atenção');
    expect(bad.devicesTone, DashboardTone.warning);
  });

  test('equal values compare equal', () {
    expect(_status(), _status());
    expect(_status().hashCode, _status().hashCode);
    expect(_status(), isNot(_status(stale: true)));
    expect(_status(), isNot(_status(problemCount: 1)));
  });
}
