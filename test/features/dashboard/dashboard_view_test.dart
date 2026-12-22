import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/stale_mark.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/dashboard/dashboard.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/app_harness.dart';
import '../monitoring/smart_fixture.dart';
import 'dashboard_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;
  final opened = <DashboardSection>[];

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
    tester.view.physicalSize = const Size(1300, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The stale timer must be cancelled before the test ends.
    addTearDown(container.dispose);
    final view = MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: Scaffold(body: DashboardView(onOpen: opened.add)),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: strings == null
            ? withPortuguese(view)
            : AppStringsScope(strings: strings, child: view),
      ),
    );
    // Sensors only arrive through the live stream, so emit once listening.
    events.forEach(engine.emit);
    await tester.pump();
  }

  final pt = AppStrings.pt;

  testWidgets('loading: no sample, no scan, no SSD reading yet', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text(pt.dashboard.waitingFirstReading), findsNWidgets(3));
    expect(
      find.text('${pt.dashboard.sensors}: ${pt.dashboard.waitingFirstReading}'),
      findsOneWidget,
    );
    expect(
      find.text('${pt.dashboard.devices}: ${pt.shell.detecting}'),
      findsOneWidget,
    );
    expect(find.text(pt.monitoring.readingSsds), findsOneWidget);
    expect(find.text(pt.dashboard.waitingOutputStatus), findsOneWidget);
    expect(find.text(pt.dashboard.noFanGroups), findsOneWidget);
    expect(find.text(pt.monitoring.staleReadings), findsNothing);
  });

  testWidgets('data: every section shows its real values', (tester) async {
    await pump(
      tester,
      events: [
        devicesUpdate([DeviceStatus.ok, DeviceStatus.ok]),
        sensorsUpdate({...healthyReading, Metrics.ssdTemp('nvme0'): 41}),
        const FansStatus([
          FanGroupStatus(group: 1, temp: 50, targetRpm: 1100, duty: 64),
          FanGroupStatus(group: 2, duty: 70, failsafe: true),
        ], hubOk: true),
        lightingUpdate({
          LightDeviceId.chassis: LightOutputState.ok,
          LightDeviceId.gpu: LightOutputState.unavailable,
        }),
        SsdsUpdated([
          SsdInfo(
            controller: 'nvme0',
            model: 'A',
            serial: '1',
            firmware: 'f',
            smart: smartLog(),
          ),
        ], DateTime(2026)),
      ],
    );
    await tester.pump();

    expect(
      find.text(
        '${pt.dashboard.devices}: ${pt.dashboard.devicesAllConnected(2)}',
      ),
      findsOneWidget,
    );
    expect(
      find.text('${pt.dashboard.sensors}: ${pt.dashboard.sensorsLive}'),
      findsOneWidget,
    );
    // CPU
    expect(find.text('52 °C'), findsOneWidget);
    expect(find.text('30 %'), findsOneWidget);
    expect(find.text('4,20 GHz'), findsOneWidget);
    // GPU
    expect(find.text('61 °C'), findsOneWidget);
    expect(find.text('2,5 / 16,0 GiB'), findsOneWidget);
    // Memory
    expect(find.text('8,0 GiB'), findsOneWidget);
    expect(find.text('de 32,0 GiB · 25 %'), findsOneWidget);
    // Cooling: groups, safe speed fallback, pump, and GPU fan
    expect(find.text('Grupo 1'), findsOneWidget);
    expect(find.text('1.100 RPM'), findsOneWidget);
    expect(find.text('64 % de potência'), findsOneWidget);
    expect(find.text(pt.dashboard.safeSpeed), findsOneWidget);
    expect(find.text('2.700 RPM'), findsOneWidget);
    expect(find.text('1.400 RPM'), findsOneWidget);
    // Lighting
    expect(find.text(pt.dashboard.outputsAvailable(1, 2)), findsOneWidget);
    expect(find.text(pt.dashboard.brightnessValue(100)), findsOneWidget);
    // Storage
    expect(find.text(pt.dashboard.driveCount(1)), findsOneWidget);
    expect(find.text('41 °C'), findsOneWidget);
    expect(find.text(pt.monitoring.healthGood), findsOneWidget);
    expect(find.text(pt.monitoring.staleReadings), findsNothing);
  });

  testWidgets('stale: a banner and a mark, with readable values', (
    tester,
  ) async {
    await pump(
      tester,
      events: [sensorsUpdate(healthyReading, at: DateTime(2026))],
    );
    await tester.pump();

    expect(find.text(pt.monitoring.staleReadings), findsOneWidget);
    expect(
      find.text('${pt.dashboard.sensors}: ${pt.dashboard.sensorsStale}'),
      findsOneWidget,
    );
    // The banner and the cards with old readings.
    expect(find.byIcon(Icons.history), findsAtLeastNWidgets(2));
    expect(
      tester.widgetList<Opacity>(find.byType(Opacity)).map((o) => o.opacity),
      everyElement(1),
    );
  });

  testWidgets('fresh values have no stale mark', (tester) async {
    await pump(tester, events: [sensorsUpdate(healthyReading)]);
    await tester.pump();
    expect(find.byType(StaleMark), findsNothing);
  });

  testWidgets('an invalid reading is named, never shown as a number', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        sensorsUpdate(healthyReading, invalid: [Metrics.cpuTctl]),
      ],
    );
    await tester.pump();

    expect(find.text(pt.monitoring.invalidReading), findsOneWidget);
    expect(find.text('52 °C'), findsNothing);
    expect(find.text('30 %'), findsOneWidget, reason: 'others stay valid');
  });

  testWidgets('a metric without a reading is a dash or "no reading"', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        sensorsUpdate({Metrics.cpuTctl: 52, 'alv2.g1': 1100}),
        sensorsUpdate({Metrics.cpuTctl: 52, 'alv2.g1': 0}),
      ],
    );
    await tester.pump();

    expect(find.text('—'), findsWidgets, reason: 'CPU usage and clock');
    expect(find.text(pt.dashboard.stopped), findsOneWidget, reason: 'group 1');
    expect(
      find.text(pt.dashboard.noReading),
      findsNWidgets(2),
      reason: 'pump and GPU fan are absent',
    );
  });

  testWidgets('empty sections explain themselves', (tester) async {
    await pump(
      tester,
      events: [
        sensorsUpdate(const {Metrics.cpuTctl: 50}),
        SsdsUpdated(const [], DateTime(2026)),
        lightingUpdate(const {}),
        devicesUpdate(const []),
      ],
    );
    await tester.pump();

    expect(find.text(pt.monitoring.noNvme), findsOneWidget);
    expect(find.text(pt.dashboard.noLightingOutputs), findsOneWidget);
    expect(find.text(pt.dashboard.noFanGroups), findsOneWidget);
    expect(
      find.text('${pt.dashboard.devices}: ${pt.dashboard.devicesNone}'),
      findsOneWidget,
    );
  });

  testWidgets('devices with problems are counted in the strip', (tester) async {
    await pump(
      tester,
      events: [
        devicesUpdate([DeviceStatus.ok, DeviceStatus.noPermission]),
      ],
    );
    await tester.pump();
    expect(
      find.text(
        '${pt.dashboard.devices}: ${pt.dashboard.devicesNeedAttention(1, 2)}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('ARGB off is shown in the lighting card', (tester) async {
    await pump(tester);
    expect(find.text(pt.lighting.argbOff), findsNothing);
    container.read(lightingProvider.notifier).setArgbOff(true);
    await tester.pump();
    expect(find.text(pt.lighting.argbOff), findsOneWidget);
  });

  testWidgets('tapping a card opens its section', (tester) async {
    await pump(tester, events: [sensorsUpdate(healthyReading)]);
    await tester.pump();

    final titles = {
      'CPU': DashboardSection.cpu,
      pt.monitoring.gpu: DashboardSection.gpu,
      pt.monitoring.memory: DashboardSection.memory,
      pt.dashboard.cooling: DashboardSection.cooling,
      pt.dashboard.lighting: DashboardSection.lighting,
      pt.monitoring.storage: DashboardSection.storage,
    };
    for (final MapEntry(:key, :value) in titles.entries) {
      await tester.tap(find.text(key));
      expect(opened.last, value, reason: key);
    }
    expect(opened, hasLength(titles.length));
  });

  testWidgets('the overview strip is not a button', (tester) async {
    await pump(tester);
    await tester.tap(
      find.text('${pt.dashboard.sensors}: ${pt.dashboard.waitingFirstReading}'),
    );
    expect(opened, isEmpty);
  });

  testWidgets('alerts card reflects off, none, active, and opening', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text(pt.alerts.dashboardNone), findsOneWidget);
    await tester.tap(find.text(pt.alerts.dashboardTitle));
    expect(opened.last, DashboardSection.alerts);

    container
        .read(alertsProvider.notifier)
        .change((c) => c.copyWith(enabled: false));
    await tester.pump();
    expect(find.text(pt.alerts.dashboardOff), findsOneWidget);

    container
        .read(alertsProvider.notifier)
        .change((c) => c.copyWith(enabled: true));
    engine.emit(
      SsdsUpdated([
        SsdInfo(
          controller: 'nvme0',
          model: 'Drive',
          serial: '1',
          firmware: 'f',
          smart: smartLog(percentageUsed: 100),
        ),
      ], DateTime.now()),
    );
    await tester.pump();
    await tester.pump();
    expect(
      find.text('${pt.alerts.ssdHealthBadTitle} · Drive', findRichText: true),
      findsOneWidget,
    );
    expect(find.text(pt.alerts.dashboardMore(1)), findsNothing);
  });

  testWidgets('English smoke test', (tester) async {
    await pump(
      tester,
      strings: AppStrings.en,
      events: [
        sensorsUpdate(healthyReading),
        devicesUpdate([DeviceStatus.ok]),
      ],
    );
    await tester.pump();

    expect(find.text('Cooling'), findsOneWidget);
    expect(find.text('Lighting'), findsOneWidget);
    expect(find.text('Storage'), findsOneWidget);
    expect(find.text('52 °C'), findsOneWidget);
    expect(find.text('1,100 RPM'), findsOneWidget);
    expect(find.text('Sensors: Live'), findsOneWidget);
    expect(find.text('Devices: 1 connected'), findsOneWidget);
  });
}
