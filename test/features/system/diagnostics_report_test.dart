import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/system/presentation/diagnostics_report.dart';
import 'package:lumivent/features/system/presentation/view_models/diagnostics_ui_state.dart';

import 'diagnostics_fixtures.dart';

void main() {
  DiagnosticsUiState state({
    bool simulated = false,
    bool stale = false,
    bool waiting = false,
    bool scanned = true,
  }) => DiagnosticsUiState(
    simulated: simulated,
    stale: stale,
    waiting: waiting,
    devices: scanned ? diagnosticsSnapshot : null,
    environmentChecks: environmentChecks,
    engineChecks: const [],
  );

  test('lists the mode, telemetry, devices, conflicts, and checks', () {
    final text = diagnosticsReport(state(), AppStrings.en);
    expect(text, contains('Lumivent diagnostics report'));
    expect(text, contains('Data source: Real hardware'));
    expect(text, contains('Telemetry: Live'));
    expect(text, contains('- AL V2 fans (Lian Li UNI FAN AL V2): Connected'));
    expect(text, contains('[firmware v0.4]'));
    expect(text, contains('No permission'));
    expect(text, contains('OpenRGB'));
    expect(text, contains('Permissions and drivers'));
    expect(text, contains('- [ok] udev rules: '));
    expect(text, contains('- [warn] Motherboard sensors (it87): '));
  });

  test('says when the data is simulated and the telemetry is stale', () {
    final text = diagnosticsReport(
      state(simulated: true, stale: true),
      AppStrings.en,
    );
    expect(text, contains('Data source: Simulated data'));
    expect(text, contains('Telemetry: Stale'));
  });

  test('says the devices are still being detected', () {
    final text = diagnosticsReport(state(scanned: false), AppStrings.en);
    expect(text, contains(AppStrings.en.devices.detectingDevices));
  });

  test('uses the Portuguese catalog', () {
    final text = diagnosticsReport(state(), AppStrings.pt);
    expect(text, contains(AppStrings.pt.system.reportTitle));
    expect(text, contains('Fonte de dados: Hardware real'));
  });

  test('does not call the telemetry live before the first reading', () {
    final text = diagnosticsReport(state(waiting: true), AppStrings.en);
    expect(text, contains('Telemetry: Waiting for the first reading'));
    expect(text, isNot(contains('Telemetry: Live')));
  });
}
