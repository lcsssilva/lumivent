import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/preferences.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

void main() {
  final pt = AppStrings.pt;

  testWidgets('the GPU temperature is the junction one and names its source', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      withPortuguese(
        MaterialApp(
          home: Scaffold(
            body: TopbarSensors(
              latest: SensorSample(DateTime(2026), const {
                Metrics.gpuEdge: 55,
                Metrics.gpuJunction: 61,
              }),
              unit: TemperatureUnit.celsius,
            ),
          ),
        ),
      ),
    );

    expect(find.text('61 °C'), findsOneWidget);
    expect(find.text('55 °C'), findsNothing);
    expect(find.byTooltip(pt.monitoring.gpuSource), findsOneWidget);
    expect(
      find.bySemanticsLabel('${pt.monitoring.gpuSource}: 61 °C'),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
