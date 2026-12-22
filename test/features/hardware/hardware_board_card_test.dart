import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_readings_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/widgets/hardware_board_card.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/preferences.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';

void main() {
  final pt = AppStrings.pt;

  Future<void> pump(WidgetTester tester, SensorHistory history) =>
      tester.pumpWidget(
        withPortuguese(
          MaterialApp(
            home: Scaffold(
              body: HardwareBoardCard(
                HardwareReadingsUiState(
                  history: history,
                  temperatureUnit: TemperatureUnit.celsius,
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('before the first reading the module is not reported missing', (
    tester,
  ) async {
    await pump(tester, const SensorHistory());
    expect(find.text(pt.monitoring.noBoardSensors), findsNothing);
    expect(find.text(pt.monitoring.noFanConnectors), findsNothing);
    expect(find.text(pt.dashboard.waitingFirstReading), findsNWidgets(2));
  });

  testWidgets('a reading without board sensors says so', (tester) async {
    await pump(
      tester,
      const SensorHistory().added(SensorSample(DateTime(2026), const {})),
    );
    expect(find.text(pt.monitoring.noBoardSensors), findsOneWidget);
    expect(find.text(pt.dashboard.waitingFirstReading), findsNothing);
  });
}
