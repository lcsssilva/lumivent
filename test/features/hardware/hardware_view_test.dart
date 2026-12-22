import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/hardware/hardware.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/app_harness.dart';
import '../dashboard/dashboard_fixtures.dart';
import 'hardware_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;
  final opened = <String>[];

  setUp(() {
    opened.clear();
    engine = FakeEngine();
    container = dashboardContainer(engine);
  });

  Future<void> pump(
    WidgetTester tester, {
    AppStrings? strings,
    Iterable<EngineEvent> events = const [],
  }) async {
    tester.view.physicalSize = const Size(1300, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The stale timer must be cancelled before the test ends.
    addTearDown(container.dispose);
    final view = MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: Scaffold(body: HardwareView(onOpen: opened.add)),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: strings == null
            ? withPortuguese(view)
            : AppStringsScope(strings: strings, child: view),
      ),
    );
    events.forEach(engine.emit);
    await tester.pump();
  }

  final pt = AppStrings.pt;

  testWidgets('before any reading: every component waits', (tester) async {
    await pump(tester);

    for (final name in [
      pt.hardware.cpu,
      pt.hardware.gpu,
      pt.hardware.motherboard,
      pt.hardware.memory,
      pt.hardware.storage,
      pt.hardware.fanHub,
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(
      find.text('${pt.hardware.sensors}: ${pt.hardware.sensorsWaiting}'),
      findsNWidgets(6),
    );
    expect(
      find.text('${pt.hardware.device}: ${pt.hardware.deviceDetecting}'),
      findsNWidgets(4),
    );
    expect(find.text(pt.monitoring.staleReadings), findsNothing);
  });

  testWidgets('data: identity, status, and capabilities per component', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        sensorsUpdate(healthyReading),
        scanOf([
          deviceOf(DeviceKind.fans, model: 'Lian Li UNI FAN AL V2'),
          deviceOf(DeviceKind.motherboard, model: 'ITE 5702'),
          deviceOf(DeviceKind.gpu, model: 'Gigabyte RGB'),
        ]),
      ],
    );

    expect(find.text('Lian Li UNI FAN AL V2'), findsOneWidget);
    expect(find.text('ITE 5702'), findsOneWidget);
    expect(find.text('Gigabyte RGB'), findsOneWidget);
    expect(
      find.text('${pt.hardware.sensors}: ${pt.hardware.sensorsLive}'),
      findsNWidgets(5),
      reason: 'storage still waits for the SSD reading',
    );
    expect(
      find.text('${pt.hardware.device}: ${pt.devices.connected}'),
      findsNWidgets(3),
    );
    expect(
      find.text('${pt.hardware.device}: ${pt.hardware.deviceNotDetected}'),
      findsOneWidget,
      reason: 'memory has no device in the scan',
    );
    expect(find.textContaining(pt.hardware.capTemperature), findsWidgets);
    expect(find.textContaining(pt.hardware.capLighting), findsWidgets);
  });

  testWidgets('a device without permission shows its status and issue', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        sensorsUpdate(healthyReading),
        scanOf([
          deviceOf(
            DeviceKind.motherboard,
            status: DeviceStatus.noPermission,
            issue: DeviceIssue.udevRules,
          ),
        ]),
      ],
    );

    expect(
      find.text('${pt.hardware.device}: ${pt.devices.noPermission}'),
      findsOneWidget,
    );
    expect(find.text(pt.devices.udevRulesHint), findsOneWidget);
    expect(
      find.textContaining(
        pt.hardware.capabilityUnavailable(pt.hardware.capLighting),
      ),
      findsOneWidget,
    );
    expect(
      find.text('${pt.hardware.sensors}: ${pt.hardware.sensorsLive}'),
      findsWidgets,
      reason: 'the sensors of the board stay available',
    );
  });

  testWidgets('conflicting programs are listed', (tester) async {
    await pump(
      tester,
      events: [
        scanOf(const [], conflicts: ['OpenRGB']),
      ],
    );
    expect(find.textContaining('OpenRGB'), findsOneWidget);
  });

  testWidgets('old readings are flagged as stale', (tester) async {
    await pump(
      tester,
      events: [sensorsUpdate(healthyReading, at: DateTime(2026))],
    );
    expect(find.text(pt.monitoring.staleReadings), findsOneWidget);
    expect(
      find.text('${pt.hardware.sensors}: ${pt.hardware.sensorsStale}'),
      findsWidgets,
    );
  });

  testWidgets('a sample without a component metric says there is no reading', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        sensorsUpdate(const {'gpu.junction': 50}),
      ],
    );
    expect(
      find.text('${pt.hardware.sensors}: ${pt.hardware.sensorsNoReading}'),
      findsWidgets,
    );
  });

  testWidgets('tapping a component reports its id', (tester) async {
    await pump(tester);
    await tester.tap(find.text(pt.hardware.fanHub));
    await tester.tap(find.text(pt.hardware.cpu));
    expect(opened, ['fan-hub', 'cpu']);
  });

  testWidgets('English smoke test', (tester) async {
    await pump(
      tester,
      strings: AppStrings.en,
      events: [sensorsUpdate(healthyReading)],
    );
    expect(find.text('Motherboard'), findsOneWidget);
    expect(find.text('Sensors: Live'), findsWidgets);
    expect(find.text('Fan hub'), findsOneWidget);
  });
}
