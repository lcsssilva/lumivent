import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/core/ui/status_tone.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_view_model.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/preferences.dart';

import '../../fake_engine.dart';
import '../../support/memory_lighting_repository.dart';
import '../explore/explore_fixtures.dart';
import '../explore/fake_effect_library.dart';
import '../fans/memory_fans_repository.dart';
import '../monitoring/smart_fixture.dart';
import 'dashboard_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;

  void start({MemoryFansRepository? fans, MemoryLightingRepository? lighting}) {
    engine = FakeEngine();
    container = dashboardContainer(engine, fans: fans, lighting: lighting);
    addTearDown(container.dispose);
    container.listen(dashboardViewModelProvider, (_, _) {});
  }

  Future<DashboardUiState> emit(Iterable<EngineEvent> events) async {
    events.forEach(engine.emit);
    await Future<void>.delayed(Duration.zero);
    return container.read(dashboardViewModelProvider);
  }

  test('before any event every section is loading or empty', () {
    start();
    final ui = container.read(dashboardViewModelProvider);
    expect(ui.status.loading, isTrue);
    expect(ui.status.devicesKnown, isFalse);
    expect(ui.cpu.loading, isTrue);
    expect(ui.gpu.loading, isTrue);
    expect(ui.memory.loading, isTrue);
    expect(ui.storage.loading, isTrue);
    expect(ui.cooling.empty, isTrue);
    expect(ui.cooling.hubOk, isNull);
    expect(ui.lighting.waiting, isTrue);
  });

  test('a sample fills the CPU, GPU, and memory sections', () async {
    start();
    final ui = await emit([sensorsUpdate(healthyReading)]);

    expect(ui.status.hasSample, isTrue);
    expect(ui.status.stale, isFalse);
    expect(ui.cpu.loading, isFalse);
    expect(ui.cpu.temp.value, 52);
    expect(ui.cpu.usage.value, 30);
    expect(ui.cpu.clock.value, 4200);
    expect(ui.cpu.tempSeries, [52]);
    expect(ui.gpu.junction.value, 61);
    expect(ui.gpu.vramTotal.value, 16.0 * gib);
    expect(ui.memory.percent, 25);
    expect(ui.memory.hasDimmTemps, isFalse, reason: 'no module reports one');
  });

  test('an implausible reading is invalid, the others stay valid', () async {
    start();
    final ui = await emit([
      sensorsUpdate(healthyReading, invalid: [Metrics.cpuTctl]),
    ]);
    expect(ui.cpu.temp.invalid, isTrue);
    expect(ui.cpu.temp.value, isNull);
    expect(ui.cpu.tone, StatusTone.warn);
    expect(ui.cpu.usage.value, 30);
  });

  test(
    'an old sample marks the sensors stale in every sensor section',
    () async {
      start();
      final ui = await emit([
        sensorsUpdate(healthyReading, at: DateTime(2026)),
      ]);
      expect(ui.status.stale, isTrue);
      expect(ui.cpu.stale, isTrue);
      expect(ui.gpu.stale, isTrue);
      expect(ui.memory.stale, isTrue);
      expect(ui.cooling.stale, isTrue);
      expect(ui.storage.stale, isTrue);
    },
  );

  test('the temperature unit comes from the preferences', () async {
    start();
    container
        .read(preferencesProvider.notifier)
        .change((p) => p.copyWith(temperatureUnit: TemperatureUnit.fahrenheit));
    final ui = await emit([sensorsUpdate(healthyReading)]);
    expect(ui.cpu.unit, TemperatureUnit.fahrenheit);
    expect(ui.gpu.unit, TemperatureUnit.fahrenheit);
    expect(ui.cooling.unit, TemperatureUnit.fahrenheit);
    expect(ui.storage.unit, TemperatureUnit.fahrenheit);
  });

  group('alerts', () {
    test('defaults to enabled with no active alerts', () {
      start();
      final ui = container.read(dashboardViewModelProvider);
      expect(ui.alerts.enabled, isTrue);
      expect(ui.alerts.hasAlerts, isFalse);
      expect(ui.alerts.tone, StatusTone.ok);
    });

    test('off shows the disabled tone and no active alerts', () {
      start();
      container
          .read(alertsProvider.notifier)
          .change((c) => c.copyWith(enabled: false));
      final ui = container.read(dashboardViewModelProvider);
      expect(ui.alerts.enabled, isFalse);
      expect(ui.alerts.tone, StatusTone.neutral);
    });

    test('active alerts expose their kinds in provider order', () async {
      start();
      final ui = await emit([
        SsdsUpdated([
          SsdInfo(
            controller: 'nvme0',
            model: 'A',
            serial: '1',
            firmware: 'f',
            smart: smartLog(percentageUsed: 100),
          ),
        ], DateTime.now()),
        devicesUpdate([DeviceStatus.ok]),
      ]);
      expect(ui.alerts.enabled, isTrue);
      expect(
        ui.alerts.alerts.map((a) => a.key.kind),
        contains(AlertKind.ssdHealthBad),
      );
      expect(ui.alerts.tone, StatusTone.danger);
    });
  });

  test('a module temperature appears only after it has been read', () async {
    start();
    final ui = await emit([
      sensorsUpdate({...healthyReading, Metrics.dimmTemp(1): 38}),
    ]);
    expect(ui.memory.dimmTemps.map((r) => r.value), [38]);
  });

  test('devices: the count and the ones not connected', () async {
    start();
    final ui = await emit([
      devicesUpdate([
        DeviceStatus.ok,
        DeviceStatus.ok,
        DeviceStatus.noPermission,
        DeviceStatus.missing,
      ]),
    ]);
    expect(ui.status.devicesKnown, isTrue);
    // The missing one was never connected: it is not a detected device.
    expect(ui.status.deviceCount, 3);
    expect(ui.status.problemCount, 1);
  });

  test(
    'devices: one that was connected and went missing is a problem',
    () async {
      start();
      await emit([
        devicesUpdate([DeviceStatus.ok, DeviceStatus.ok, DeviceStatus.missing]),
      ]);
      final ui = await emit([
        devicesUpdate([
          DeviceStatus.ok,
          DeviceStatus.missing,
          DeviceStatus.missing,
        ]),
      ]);
      expect(ui.status.deviceCount, 2);
      expect(ui.status.problemCount, 1);
    },
  );

  group('cooling', () {
    test(
      'lists the groups that have a reading, with names and status',
      () async {
        final fans = MemoryFansRepository();
        fans.config = fans.config.replaced(
          fans.config[1].copyWith(name: 'Front'),
        );
        start(fans: fans);
        final ui = await emit([
          sensorsUpdate(healthyReading),
          const FansStatus([
            FanGroupStatus(group: 1, temp: 50, targetRpm: 1100, duty: 64),
            FanGroupStatus(group: 2, duty: 70, failsafe: true),
          ], hubOk: true),
        ]);

        expect(ui.cooling.groups.map((g) => g.group), [1, 2]);
        final one = ui.cooling.groups[0];
        expect(one.name, 'Front');
        expect(one.rpm.value, 1100);
        expect(one.duty, 64);
        expect(one.failsafe, isFalse);
        final two = ui.cooling.groups[1];
        expect(two.name, isEmpty);
        expect(two.failsafe, isTrue);
        expect(ui.cooling.hubOk, isTrue);
        expect(ui.cooling.pump.value, 2700);
        expect(ui.cooling.gpuFan.value, 1400);
        expect(ui.cooling.gpuFanState, GpuFanState.spinning);
      },
    );

    test('a port that never turned is not a fan', () async {
      start();
      final ui = await emit([
        sensorsUpdate({
          ...healthyReading,
          'alv2.g0': 0,
          'alv2.g1': 0,
          'alv2.g2': 0,
          'alv2.g3': 0,
        }),
      ]);
      expect(ui.cooling.groups, isEmpty);
    });

    test('a group that turned and then stopped stays listed', () async {
      start();
      await emit([sensorsUpdate(healthyReading)]);
      final ui = await emit([
        sensorsUpdate({...healthyReading, 'alv2.g2': 0, 'alv2.g3': 0}),
      ]);
      expect(ui.cooling.groups.map((g) => g.group), [1, 2]);
      expect(ui.cooling.groups.last.stopped, isTrue);
    });

    test('a group stopped for longer than the history stays listed', () async {
      start();
      final ui = await emit([
        sensorsUpdate({...healthyReading, 'alv2.g3': 0}),
        for (var i = 0; i < 400; i++)
          sensorsUpdate({
            ...healthyReading,
            'alv2.g1': 0,
            'alv2.g2': 0,
            'alv2.g3': 0,
          }),
      ]);
      expect(ui.cooling.groups.map((g) => g.group), [1, 2]);
      expect(ui.cooling.groups.every((g) => g.stopped), isTrue);
    });

    test('a group that stops reading keeps its row with no reading', () async {
      start();
      await emit([sensorsUpdate(healthyReading)]);
      final ui = await emit([
        sensorsUpdate({
          for (final e in healthyReading.entries)
            if (e.key != 'alv2.g2') e.key: e.value,
        }),
      ]);
      final two = ui.cooling.groups.firstWhere((g) => g.group == 2);
      expect(two.rpm.missing, isTrue);
      expect(two.stopped, isFalse);
    });

    test(
      'a stopped GPU fan is zero-fan when cool and a fault when hot',
      () async {
        start();
        var ui = await emit([
          sensorsUpdate({
            ...healthyReading,
            Metrics.gpuFan: 0,
            Metrics.gpuJunction: 40,
          }),
        ]);
        expect(ui.cooling.gpuFanState, GpuFanState.zeroFan);
        ui = await emit([
          sensorsUpdate({
            ...healthyReading,
            Metrics.gpuFan: 0,
            Metrics.gpuJunction: 90,
          }),
        ]);
        expect(ui.cooling.gpuFanState, GpuFanState.stoppedHot);
        expect(ui.cooling.tone, StatusTone.danger);
      },
    );

    test('a missing pump reading is carried as missing', () async {
      start();
      final ui = await emit([
        sensorsUpdate({
          for (final e in healthyReading.entries)
            if (e.key != 'board.fan.cpu') e.key: e.value,
        }),
      ]);
      expect(ui.cooling.pump.missing, isTrue);
    });

    test('an unavailable hub is reported', () async {
      start();
      final ui = await emit([
        sensorsUpdate(healthyReading),
        const FansStatus([], hubOk: false),
      ]);
      expect(ui.cooling.hubOk, isFalse);
      expect(ui.cooling.tone, StatusTone.danger);
    });
  });

  group('lighting', () {
    test('an installed effect is named by its title', () async {
      engine = FakeEngine();
      container = dashboardContainer(
        engine,
        lighting: MemoryLightingRepository()
          ..config = LightingConfig(effectId: htmlEffectId('rain')),
        overrides: [
          effectLibraryProvider.overrideWithValue(
            FakeEffectLibrary([installedEffect('rain', 'Matrix Rain')]),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(dashboardViewModelProvider, (_, _) {});
      await container.read(installedEffectsProvider.future);

      final ui = await emit([
        lightingUpdate({LightDeviceId.chassis: LightOutputState.ok}),
      ]);
      expect(ui.lighting.effectTitle, 'Matrix Rain');
    });

    test('reports the effect and counts the outputs by state', () async {
      start(
        lighting: MemoryLightingRepository()
          ..config = LightingConfig(effectId: 'breathing', brightness: .6),
      );
      final ui = await emit([
        lightingUpdate({
          LightDeviceId.alv2Group1: LightOutputState.ok,
          LightDeviceId.chassis: LightOutputState.ok,
          LightDeviceId.gpu: LightOutputState.unavailable,
          LightDeviceId.ram1: LightOutputState.unsupported,
        }),
      ]);
      expect(ui.lighting.effectId, 'breathing');
      expect(ui.lighting.effectTitle, isNotEmpty);
      expect(ui.lighting.brightnessPercent, 60);
      expect(ui.lighting.argbOff, isFalse);
      expect(ui.lighting.total, 4);
      expect(ui.lighting.available, 2);
      expect(ui.lighting.unavailable, 1);
      expect(ui.lighting.tone, StatusTone.warn);
    });

    test('hub ports without fans are not counted', () async {
      start();
      final ui = await emit([
        lightingUpdate({
          // Port 0 has no fans in the default config.
          LightDeviceId.alv2Group0: LightOutputState.unavailable,
          LightDeviceId.alv2Group1: LightOutputState.ok,
        }),
      ]);
      expect(ui.lighting.total, 1);
      expect(ui.lighting.unavailable, 0);
    });

    test('an engine report without outputs is empty', () async {
      start();
      final ui = await emit([lightingUpdate(const {})]);
      expect(ui.lighting.waiting, isFalse);
      expect(ui.lighting.empty, isTrue);
    });

    test('ARGB off is carried from the configuration', () async {
      start(
        lighting: MemoryLightingRepository()
          ..config = LightingConfig(argbOff: true),
      );
      expect(
        container.read(dashboardViewModelProvider).lighting.argbOff,
        isTrue,
      );
    });
  });

  group('storage', () {
    test('takes the hottest temperature and the worst health', () async {
      start();
      final ui = await emit([
        sensorsUpdate({...healthyReading, Metrics.ssdTemp('nvme0'): 41}),
        SsdsUpdated([
          SsdInfo(
            controller: 'nvme0',
            model: 'A',
            serial: '1',
            firmware: 'f',
            smart: smartLog(),
          ),
          SsdInfo(
            controller: 'nvme1',
            model: 'B',
            serial: '2',
            firmware: 'f',
            smart: smartLog(percentageUsed: 95),
          ),
        ], DateTime(2026)),
      ]);
      expect(ui.storage.loading, isFalse);
      expect(ui.storage.driveCount, 2);
      // nvme0 has a live 41 °C; nvme1 falls back to its SMART composite 40.85.
      expect(ui.storage.hottestCelsius, 41);
      expect(ui.storage.worstHealth, SsdHealth.caution);
    });

    test('a SMART log without temperature is not -273 degrees', () async {
      start();
      final ui = await emit([
        SsdsUpdated([
          SsdInfo(
            controller: 'nvme0',
            model: 'A',
            serial: '1',
            firmware: 'f',
            smart: smartLog(compositeKelvin: 0),
          ),
        ], DateTime(2026)),
      ]);
      expect(ui.storage.hottestCelsius, isNull);
    });

    test('drives without SMART have no health', () async {
      start();
      final ui = await emit([
        SsdsUpdated(const [
          SsdInfo(controller: 'nvme0', model: 'A', serial: '1', firmware: 'f'),
        ], DateTime(2026)),
      ]);
      expect(ui.storage.driveCount, 1);
      expect(ui.storage.worstHealth, isNull);
      expect(ui.storage.hottestCelsius, isNull);
    });

    test('no drive is an empty section, not a loading one', () async {
      start();
      final ui = await emit([SsdsUpdated(const [], DateTime(2026))]);
      expect(ui.storage.empty, isTrue);
    });
  });

  group('rebuild scope', () {
    test('a change to one section leaves the others equal', () async {
      start();
      final before = await emit([sensorsUpdate(healthyReading)]);
      final after = await emit([
        sensorsUpdate({...healthyReading, Metrics.gpuJunction: 70}),
      ]);

      expect(after.gpu, isNot(before.gpu));
      expect(after.memory, before.memory);
      expect(after.lighting, before.lighting);
      expect(after.storage, before.storage);
      expect(after.status, before.status);
    });

    test('a section watcher is not notified by another section', () async {
      start();
      await emit([sensorsUpdate(healthyReading)]);
      var lightingBuilds = 0, gpuBuilds = 0;
      container.listen(
        dashboardViewModelProvider.select((s) => s.lighting),
        (_, _) => lightingBuilds++,
      );
      container.listen(
        dashboardViewModelProvider.select((s) => s.gpu),
        (_, _) => gpuBuilds++,
      );

      await emit([
        sensorsUpdate({...healthyReading, Metrics.gpuJunction: 70}),
      ]);
      expect(gpuBuilds, 1);
      expect(lightingBuilds, 0);

      await emit([
        lightingUpdate({LightDeviceId.gpu: LightOutputState.ok}),
      ]);
      expect(lightingBuilds, 1);
      expect(gpuBuilds, 1);
    });
  });
}
