// Rebuild scope of the dashboard under a 1 Hz telemetry stream (plan F10,
// `docs/architecture/frontend-architecture.md` — "Update and rendering
// policy").
//
// `debugOnRebuildDirtyWidget` is called for every element Flutter rebuilds, so
// a card that does not appear in [builds] did not rebuild at all. The first
// frame is not counted: [pump] fills every card, then clears the counts.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/dashboard/dashboard.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_alerts_card.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_cooling_card.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_cpu_card.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_gpu_card.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_lighting_card.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_memory_card.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_status_strip.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_storage_card.dart';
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
  final builds = <Type, int>{};

  /// The widgets whose rebuilds are counted; the page itself and the overview
  /// strip are not cards and must not rebuild for a reading.
  const counted = <Type>{
    DashboardView,
    DashboardStatusStrip,
    DashboardCpuCard,
    DashboardGpuCard,
    DashboardMemoryCard,
    DashboardCoolingCard,
    DashboardLightingCard,
    DashboardStorageCard,
    DashboardAlertsCard,
  };

  const cardTypes = <Type>{
    DashboardCpuCard,
    DashboardGpuCard,
    DashboardMemoryCard,
    DashboardCoolingCard,
    DashboardLightingCard,
    DashboardStorageCard,
    DashboardAlertsCard,
  };

  // A healthy machine; the SSD temperature is part of the sample so the storage
  // card has a value that a later sample can leave untouched or change.
  final base = <String, double>{
    ...healthyReading,
    Metrics.ssdTemp('nvme0'): 41,
  };

  int count(Type type) => builds[type] ?? 0;

  setUp(() {
    builds.clear();
    engine = FakeEngine();
    container = dashboardContainer(engine);
    debugOnRebuildDirtyWidget = (element, _) {
      final type = element.widget.runtimeType;
      if (counted.contains(type)) {
        builds.update(type, (n) => n + 1, ifAbsent: () => 1);
      }
    };
  });

  tearDown(() {
    debugOnRebuildDirtyWidget = null;
  });

  // An event arrives through the engine stream in a microtask and schedules a
  // frame; the next frame builds it. Two pumps reproduce the 60 Hz frame loop
  // serving a 1 Hz event, so each sample is built exactly once.
  Future<void> frame(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1300, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The stale timer must be cancelled before the test ends.
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: withPortuguese(
          MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: Scaffold(body: DashboardView(onOpen: (_) {})),
          ),
        ),
      ),
    );
    // One frame with every source filled, so each card has data to compare.
    engine.emit(devicesUpdate([DeviceStatus.ok, DeviceStatus.ok]));
    engine.emit(sensorsUpdate(base));
    engine.emit(
      const FansStatus([
        FanGroupStatus(group: 1, temp: 50, targetRpm: 1100, duty: 64),
        FanGroupStatus(group: 2, duty: 70, failsafe: true),
      ], hubOk: true),
    );
    engine.emit(lightingUpdate({LightDeviceId.chassis: LightOutputState.ok}));
    engine.emit(
      SsdsUpdated([
        SsdInfo(
          controller: 'nvme0',
          model: 'A',
          serial: '1',
          firmware: 'f',
          smart: smartLog(),
        ),
      ], DateTime(2026)),
    );
    await frame(tester);
    builds.clear();
  }

  testWidgets('a minute of CPU readings at 1 Hz rebuilds only the CPU and GPU '
      'cards', (tester) async {
    await pump(tester);

    for (var second = 0; second < 60; second++) {
      engine.emit(sensorsUpdate({...base, Metrics.cpuTctl: 52 + second / 10}));
      await frame(tester);
    }

    // Both cards chart a series: every sample adds a point to the CPU series
    // and to the GPU series (a flat point), so both cards rebuild. Nothing
    // else on the page does.
    expect(count(DashboardCpuCard), 60);
    expect(count(DashboardGpuCard), 60);
    for (final type in cardTypes.where(
      (t) => t != DashboardCpuCard && t != DashboardGpuCard,
    )) {
      expect(count(type), 0, reason: '$type rebuilt for a CPU temperature');
    }
    expect(count(DashboardStatusStrip), 0);
    expect(count(DashboardView), 0, reason: 'the page itself does not rebuild');
  });

  testWidgets('a GPU reading rebuilds the GPU card and the CPU series only', (
    tester,
  ) async {
    await pump(tester);

    engine.emit(sensorsUpdate({...base, Metrics.gpuJunction: 70}));
    await frame(tester);

    expect(count(DashboardGpuCard), 1);
    expect(count(DashboardCpuCard), 1, reason: 'its series gains a point');
    for (final type in [
      DashboardMemoryCard,
      DashboardCoolingCard,
      DashboardLightingCard,
      DashboardStorageCard,
      DashboardAlertsCard,
    ]) {
      expect(count(type), 0, reason: '$type rebuilt for a GPU reading');
    }
    expect(count(DashboardStatusStrip), 0);
  });

  testWidgets('a sample that changes every reading rebuilds each card once', (
    tester,
  ) async {
    await pump(tester);

    engine.emit(
      sensorsUpdate({
        ...base,
        Metrics.cpuTctl: 60,
        Metrics.cpuUsage: 35,
        Metrics.cpuClock: 4300,
        Metrics.gpuJunction: 70,
        Metrics.gpuUsage: 20,
        Metrics.gpuPower: 90,
        Metrics.gpuVramUsed: 3.0 * gib,
        Metrics.memUsed: 9.0 * gib,
        'alv2.g1': 1300,
        Metrics.ssdTemp('nvme0'): 45,
      }),
    );
    await frame(tester);

    for (final type in [
      DashboardCpuCard,
      DashboardGpuCard,
      DashboardMemoryCard,
      DashboardCoolingCard,
      DashboardStorageCard,
    ]) {
      expect(count(type), 1, reason: '$type rebuilt for its own reading');
    }
    expect(count(DashboardLightingCard), 0);
    expect(count(DashboardAlertsCard), 0);
    expect(count(DashboardStatusStrip), 0);
    expect(count(DashboardView), 0);
  });

  testWidgets('a lighting status rebuilds only the lighting card', (
    tester,
  ) async {
    await pump(tester);

    engine.emit(
      lightingUpdate({LightDeviceId.chassis: LightOutputState.unavailable}),
    );
    await frame(tester);

    expect(count(DashboardLightingCard), 1);
    for (final type in cardTypes.where((t) => t != DashboardLightingCard)) {
      expect(count(type), 0, reason: '$type rebuilt for a lighting status');
    }
    expect(count(DashboardView), 0);
  });

  testWidgets('a device scan rebuilds only the overview strip', (tester) async {
    await pump(tester);

    engine.emit(devicesUpdate([DeviceStatus.ok, DeviceStatus.noPermission]));
    await frame(tester);

    expect(count(DashboardStatusStrip), 1);
    for (final type in cardTypes) {
      expect(count(type), 0, reason: '$type rebuilt for a device scan');
    }
    expect(count(DashboardView), 0);
  });
}
