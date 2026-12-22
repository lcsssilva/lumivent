import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/hardware/hardware.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/infrastructure/nvme_ssd_reader.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/preferences.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/app_harness.dart';
import '../dashboard/dashboard_fixtures.dart';
import '../monitoring/smart_fixture.dart';
import 'hardware_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;
  var backs = 0;

  setUp(() {
    backs = 0;
    engine = FakeEngine();
    container = dashboardContainer(engine);
  });

  Future<void> pump(
    WidgetTester tester,
    String slug, {
    AppStrings? strings,
    Iterable<EngineEvent> events = const [],
  }) async {
    tester.view.physicalSize = const Size(1300, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The stale timer must be cancelled before the test ends.
    addTearDown(container.dispose);
    final view = MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: Scaffold(
        body: HardwareDetailView(slug: slug, onBack: () => backs++),
      ),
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

  testWidgets('cpu: the CPU card with its readings and capabilities', (
    tester,
  ) async {
    await pump(tester, 'cpu', events: [sensorsUpdate(healthyReading)]);

    expect(find.text('52 °C'), findsOneWidget);
    expect(find.text('4,20 GHz'), findsOneWidget);
    expect(find.text('30 %'), findsWidgets);
    expect(find.text(pt.hardware.capTemperature), findsOneWidget);
    expect(find.text(pt.hardware.capClock), findsOneWidget);
    expect(
      find.text('${pt.hardware.sensors}: ${pt.hardware.sensorsLive}'),
      findsOneWidget,
    );
    expect(
      find.textContaining('${pt.hardware.device}:'),
      findsNothing,
      reason: 'the CPU has no RGB device',
    );
  });

  testWidgets('a hub port that never turned is not listed', (tester) async {
    await pump(
      tester,
      'fan-hub',
      events: [
        sensorsUpdate({...healthyReading, 'alv2.g3': 0}),
      ],
    );

    expect(find.text(pt.common.groupName(1)), findsOneWidget);
    expect(find.text(pt.common.groupName(3)), findsNothing);
  });

  testWidgets('a SMART log without temperature shows no reading', (
    tester,
  ) async {
    await pump(
      tester,
      'storage',
      events: [
        SsdsUpdated([
          SsdInfo(
            controller: 'nvme0',
            model: 'Drive',
            serial: '1',
            firmware: 'f',
            smart: smartLog(compositeKelvin: 0),
          ),
        ], DateTime(2026)),
      ],
    );

    expect(find.text('Drive'), findsWidgets);
    expect(find.textContaining('-273'), findsNothing);
    expect(find.textContaining('−273'), findsNothing);

    await tester.tap(find.text(pt.common.details));
    await tester.pumpAndSettle();
    expect(find.textContaining('-273'), findsNothing);
    expect(find.textContaining('−273'), findsNothing);
  });

  testWidgets('gpu: junction headline, zero-fan, device and output', (
    tester,
  ) async {
    await pump(
      tester,
      'gpu',
      events: [
        sensorsUpdate({
          ...healthyReading,
          Metrics.gpuFan: 0,
          Metrics.gpuJunction: 47,
        }),
        scanOf([deviceOf(DeviceKind.gpu, model: 'Gigabyte RGB')]),
        lightingUpdate({LightDeviceId.gpu: LightOutputState.ok}),
      ],
    );

    expect(find.text('47 °C'), findsOneWidget);
    expect(find.text('junction'), findsOneWidget);
    expect(find.text('parado (zero-fan)'), findsOneWidget);
    expect(find.text('Gigabyte RGB'), findsWidgets);
    expect(find.text(pt.hardware.lightingOutputs), findsOneWidget);
    expect(find.text(pt.hardware.outputAvailable), findsOneWidget);
    // The device tile and the output row both name the graphics card.
    expect(find.text(pt.lighting.graphicsCard), findsNWidgets(2));
  });

  testWidgets('motherboard: only the board sensors that were seen', (
    tester,
  ) async {
    await pump(
      tester,
      'motherboard',
      events: [
        sensorsUpdate(const {
          'board.vrm': 48,
          'board.fan.cpu': 2721,
          'board.fan.sys1': 0,
        }),
        scanOf([deviceOf(DeviceKind.motherboard, model: 'ITE 5702')]),
      ],
    );

    expect(find.text('VRM MOS'), findsOneWidget);
    expect(find.text('Bomba (CPU_FAN)'), findsOneWidget);
    expect(
      find.text('System 1'),
      findsNothing,
      reason: 'connector without RPM is hidden',
    );
    expect(find.text('ITE 5702'), findsWidgets);
  });

  testWidgets('memory: used, total, and the module temperatures', (
    tester,
  ) async {
    await pump(
      tester,
      'memory',
      events: [
        sensorsUpdate({...healthyReading, Metrics.dimmTemp(1): 38}),
        scanOf([
          deviceOf(DeviceKind.memory, id: 'ram1', slot: 1, model: 'Fury'),
          deviceOf(
            DeviceKind.memory,
            id: 'ram2',
            slot: 2,
            model: 'Fury',
            status: DeviceStatus.unavailable,
            issue: DeviceIssue.memoryBus,
          ),
        ]),
        lightingUpdate({
          LightDeviceId.ram1: LightOutputState.ok,
          LightDeviceId.ram2: LightOutputState.unavailable,
        }),
      ],
    );

    expect(find.text('8,0 GiB'), findsOneWidget);
    expect(find.text('38 °C'), findsOneWidget);
    expect(find.text(pt.devices.memoryBusHint), findsWidgets);
    expect(find.text(pt.hardware.outputAvailable), findsOneWidget);
    // The status of the device and the state of its output.
    expect(find.text(pt.hardware.outputUnavailable), findsNWidgets(2));
  });

  testWidgets('fan hub: group RPM and a missing hub stays visible', (
    tester,
  ) async {
    await pump(
      tester,
      'fan-hub',
      events: [
        sensorsUpdate(const {'alv2.g0': 0, 'alv2.g1': 1005}),
        scanOf([
          deviceOf(
            DeviceKind.fans,
            status: DeviceStatus.missing,
            issue: DeviceIssue.fanUsbCable,
          ),
        ]),
      ],
    );

    expect(find.text('Grupo 1'), findsOneWidget);
    expect(find.text('Grupo 0'), findsNothing, reason: 'group 0 is empty');
    expect(find.text('1.005 rpm'), findsOneWidget);
    expect(
      find.text('${pt.hardware.device}: ${pt.devices.notFound}'),
      findsOneWidget,
    );
    expect(find.text(pt.devices.fanUsbCableHint), findsOneWidget);
  });

  testWidgets('storage: SSD health, SMART table, and the unit preference', (
    tester,
  ) async {
    await pump(tester, 'storage');
    expect(find.text('Lendo SSDs…'), findsOneWidget);

    engine.emit(
      sensorsUpdate({Metrics.ssdTemp('nvme0'): 41, Metrics.cpuTctl: 52}),
    );
    final log = parseNvmeSmartLog(smartLogBytes())!;
    engine.emit(
      SsdsUpdated([
        SsdInfo(
          controller: 'nvme0',
          model: 'KINGSTON SFYRS1000G',
          serial: 'S1',
          firmware: 'EIFK31.6',
          capacityBytes: 1000204886016,
          smart: log,
        ),
        const SsdInfo(
          controller: 'nvme1',
          model: 'KINGSTON SNV3S1000G',
          serial: 'S2',
          firmware: 'ERFK1N.3',
          smartError: SsdSmartError(SsdErrorKind.helperMissing),
        ),
      ], DateTime(2026)),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Boa'), findsOneWidget);
    expect(find.text('98 %'), findsOneWidget);
    expect(find.text('12,4 TB'), findsWidgets);
    expect(find.text('1.820 h'), findsOneWidget);
    expect(find.text('Sem SMART'), findsOneWidget);
    expect(find.textContaining('pacote lumivent'), findsOneWidget);
    expect(
      find.text('KINGSTON SFYRS1000G, KINGSTON SNV3S1000G'),
      findsOneWidget,
      reason: 'the identity lists the real drive models',
    );

    await tester.tap(find.text('Detalhes').first);
    await tester.pumpAndSettle();
    expect(find.text('Percentual usado'), findsOneWidget);
    expect(find.text('Sensor de temperatura 2'), findsOneWidget);
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();

    expect(
      find.text('atualiza a cada minuto · lido às 00:00:00'),
      findsOneWidget,
    );

    container
        .read(preferencesProvider.notifier)
        .change((p) => p.copyWith(temperatureUnit: TemperatureUnit.fahrenheit));
    await tester.pump();
    expect(find.text('106 °F'), findsOneWidget);
  });

  testWidgets('an invalid reading and an old sample are shown distinctly', (
    tester,
  ) async {
    await pump(
      tester,
      'cpu',
      events: [
        sensorsUpdate(
          const {Metrics.cpuTctl: 255, Metrics.cpuUsage: 30},
          invalid: const [Metrics.cpuTctl],
          at: DateTime(2026),
        ),
      ],
    );

    expect(find.text('inválido'), findsOneWidget);
    expect(find.textContaining('Desatualizado'), findsWidgets);
    expect(find.text('255 °C'), findsNothing);
  });

  testWidgets('no reading and no scan yet: explicit states, nothing hidden', (
    tester,
  ) async {
    await pump(tester, 'gpu');
    expect(
      find.text('${pt.hardware.sensors}: ${pt.hardware.sensorsWaiting}'),
      findsOneWidget,
    );
    expect(
      find.text('${pt.hardware.device}: ${pt.hardware.deviceDetecting}'),
      findsOneWidget,
    );
    expect(find.text(pt.hardware.waitingOutputStatus), findsOneWidget);
    expect(find.text(pt.hardware.noCapabilities), findsOneWidget);
  });

  testWidgets('an unknown id says so and offers the way back', (tester) async {
    await pump(tester, 'toaster');

    expect(find.text(pt.hardware.notFoundTitle), findsOneWidget);
    expect(find.text(pt.hardware.notFoundBody('toaster')), findsOneWidget);
    // The back button of the page and the one of the state.
    expect(find.text(pt.hardware.back), findsNWidgets(2));
    await tester.tap(find.text(pt.hardware.back).last);
    expect(backs, 1);
  });

  testWidgets('the back button returns to the list', (tester) async {
    await pump(tester, 'cpu');
    await tester.tap(find.text(pt.hardware.back));
    expect(backs, 1);
  });

  testWidgets('every component fits a narrow window without overflow', (
    tester,
  ) async {
    for (final slug in [
      'cpu',
      'gpu',
      'motherboard',
      'memory',
      'storage',
      'fan-hub',
    ]) {
      container = dashboardContainer(engine);
      await pump(
        tester,
        slug,
        events: [
          sensorsUpdate(healthyReading),
          scanOf([
            deviceOf(DeviceKind.fans),
            deviceOf(DeviceKind.motherboard, status: DeviceStatus.error),
            deviceOf(DeviceKind.gpu),
          ]),
        ],
      );
      tester.view.physicalSize = const Size(800, 600);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: slug);
    }
  });

  testWidgets('English smoke test', (tester) async {
    await pump(
      tester,
      'fan-hub',
      strings: AppStrings.en,
      events: [
        sensorsUpdate(healthyReading),
        scanOf([deviceOf(DeviceKind.fans)]),
      ],
    );
    expect(find.text('Fan hub'), findsOneWidget);
    expect(find.text('CAPABILITIES'), findsOneWidget);
    expect(find.text('Back to hardware'), findsOneWidget);
    expect(find.text('Lighting output'), findsOneWidget);
  });
}
