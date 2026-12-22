import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/monitoring/application/sensors_stale_notifier.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/application/preferences_notifier.dart';

import '../../fake_engine.dart';
import '../../support/memory_alerts_repository.dart';
import '../../support/memory_preferences_repository.dart';
import '../../support/recording_desktop_notifier.dart';
import '../fans/memory_fans_repository.dart';
import 'fake_alert_clock.dart';

void main() {
  late FakeEngine engine;
  late FakeAlertClock clock;
  late ProviderContainer container;

  void start() {
    engine = FakeEngine();
    clock = FakeAlertClock();
    container = ProviderContainer(
      overrides: [
        engineProvider.overrideWithValue(engine),
        alertsRepositoryProvider.overrideWithValue(MemoryAlertsRepository()),
        desktopNotifierProvider.overrideWithValue(RecordingDesktopNotifier()),
        alertsClockProvider.overrideWithValue(clock.now),
        sensorClockProvider.overrideWithValue(clock.now),
        preferencesRepositoryProvider.overrideWithValue(
          MemoryPreferencesRepository(),
        ),
        fansRepositoryProvider.overrideWithValue(MemoryFansRepository()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(alertsProvider, (_, _) {});
  }

  Future<void> settle() async {
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> reading(Map<String, double> values) async {
    engine.emit(SensorsUpdated(SensorSample.checked(clock.t, values)));
    await settle();
  }

  List<Alert> active() => container.read(alertsProvider).active;

  test('a pump that stops turning fires critical after 10 s', () async {
    start();
    final pump = Metrics.boardFans.first.id;
    await reading({pump: 2200});

    clock.advance(const Duration(seconds: 1));
    await reading({pump: 0});
    expect(active(), isEmpty);

    clock.advance(const Duration(seconds: 10));
    await reading({pump: 0});
    final alert = active().single;
    expect(alert.key.kind, AlertKind.pumpStopped);
    expect(alert.severity, AlertSeverity.critical);
    expect(alert.area, AlertArea.cooling);
  });

  test('a hot GPU with a stopped fan fires critical', () async {
    start();
    await reading({Metrics.gpuFan: 1400, Metrics.gpuJunction: 60});

    clock.advance(const Duration(seconds: 1));
    await reading({Metrics.gpuFan: 0, Metrics.gpuJunction: 90});
    expect(active(), isEmpty);

    clock.advance(const Duration(seconds: 10));
    await reading({Metrics.gpuFan: 0, Metrics.gpuJunction: 90});
    final alert = active().single;
    expect(alert.key.kind, AlertKind.gpuFanStopped);
    expect(alert.severity, AlertSeverity.critical);
    expect(alert.area, AlertArea.gpu);
  });

  test('a commanded hub group that stops fires a warning', () async {
    start();
    const status = FansStatus([
      FanGroupStatus(group: 1, duty: 80),
    ], hubOk: true);
    engine
      ..emit(
        SensorsUpdated(
          SensorSample.checked(clock.t, {Metrics.alv2Rpm(1): 1100}),
        ),
      )
      ..emit(status);
    await settle();
    expect(active(), isEmpty);

    clock.advance(const Duration(seconds: 1));
    engine
      ..emit(
        SensorsUpdated(SensorSample.checked(clock.t, {Metrics.alv2Rpm(1): 0})),
      )
      ..emit(status);
    await settle();
    expect(active(), isEmpty);

    clock.advance(const Duration(seconds: 10));
    engine
      ..emit(
        SensorsUpdated(SensorSample.checked(clock.t, {Metrics.alv2Rpm(1): 0})),
      )
      ..emit(status);
    await settle();
    final alert = active().single;
    expect(alert.key.kind, AlertKind.fanStopped);
    expect(alert.key.subject, '1');
    expect(alert.severity, AlertSeverity.warning);
    expect(alert.area, AlertArea.cooling);
    final name = container.read(fansProvider)[1].name;
    expect(name, isEmpty);
    expect(alert.subjectName, isNull, reason: 'unnamed group falls back');
  });

  Future<void> hub(double rpm, int? duty) async {
    engine
      ..emit(
        SensorsUpdated(
          SensorSample.checked(clock.t, {Metrics.alv2Rpm(1): rpm}),
        ),
      )
      ..emit(FansStatus([FanGroupStatus(group: 1, duty: duty)], hubOk: true));
    await settle();
  }

  test('a group stopped on purpose by start/stop raises no alert', () async {
    start();
    await hub(1100, 40);
    for (var i = 0; i < 3; i++) {
      clock.advance(const Duration(seconds: 6));
      await hub(0, fanStopDuty);
    }
    expect(active(), isEmpty);
  });

  test(
    'a sensor-loss grace neither raises nor clears the stopped fan',
    () async {
      start();
      await hub(1100, 80);
      for (var i = 0; i < 3; i++) {
        clock.advance(const Duration(seconds: 6));
        await hub(0, 80);
      }
      expect(active().single.key.kind, AlertKind.fanStopped);

      // Without a temperature the loop reports no duty.
      for (var i = 0; i < 3; i++) {
        clock.advance(const Duration(seconds: 6));
        await hub(0, null);
      }
      expect(active().single.key.kind, AlertKind.fanStopped);
    },
  );

  test('devices lost after connecting map to their component area', () async {
    start();
    DeviceSnapshot snapshot(DeviceStatus status) => DeviceSnapshot(
      devices: [
        for (final kind in DeviceKind.values)
          DeviceInfo(
            id: kind.name,
            kind: kind,
            label: switch (kind) {
              DeviceKind.fans => DeviceLabel.alv2Fans,
              DeviceKind.motherboard => DeviceLabel.boardAndCase,
              DeviceKind.memory => DeviceLabel.memoryModules,
              DeviceKind.gpu => DeviceLabel.graphicsCard,
            },
            model: 'Model ${kind.name}',
            status: status,
          ),
      ],
      conflicts: const [],
      scannedAt: clock.t,
    );

    engine.emit(DevicesChanged(snapshot(DeviceStatus.ok)));
    await settle();
    expect(active(), isEmpty, reason: 'not reported lost yet');

    clock.advance(const Duration(seconds: 1));
    engine.emit(DevicesChanged(snapshot(DeviceStatus.missing)));
    await settle();
    expect(active(), isEmpty);

    clock.advance(const Duration(seconds: 5));
    engine.emit(DevicesChanged(snapshot(DeviceStatus.missing)));
    await settle();
    expect(active(), hasLength(4));
    expect(active().map((a) => a.key.kind), everyElement(AlertKind.deviceLost));
    expect(
      {for (final a in active()) a.subjectName: a.area},
      {
        'Model fans': AlertArea.fanHub,
        'Model motherboard': AlertArea.motherboard,
        'Model memory': AlertArea.memory,
        'Model gpu': AlertArea.gpu,
      },
    );
  });

  group('fan hub control', () {
    DeviceSnapshot snapshot(DeviceStatus status) => DeviceSnapshot(
      devices: [
        DeviceInfo(
          id: 'alv2',
          kind: DeviceKind.fans,
          label: DeviceLabel.alv2Fans,
          model: 'Hub',
          status: status,
        ),
      ],
      conflicts: const [],
      scannedAt: clock.t,
    );

    Future<void> cycle({required bool hubOk}) async {
      engine.emit(FansStatus(const [], hubOk: hubOk));
      await settle();
    }

    Future<void> hold({required bool hubOk}) async {
      for (var i = 0; i < 7; i++) {
        await cycle(hubOk: hubOk);
        clock.advance(const Duration(seconds: 1));
      }
    }

    test('lost and regained while the scan still finds the hub', () async {
      start();
      engine.emit(DevicesChanged(snapshot(DeviceStatus.ok)));
      await hold(hubOk: true);
      expect(active(), isEmpty);

      await hold(hubOk: false);
      final alert = active().single;
      expect(alert.key.kind, AlertKind.deviceLost);
      expect(alert.key.subject, 'alv2');
      expect(alert.area, AlertArea.fanHub);

      await hold(hubOk: true);
      expect(active(), isEmpty);
    });

    test('lost and reported missing by the scan is one alert', () async {
      start();
      engine.emit(DevicesChanged(snapshot(DeviceStatus.ok)));
      await hold(hubOk: true);

      engine.emit(DevicesChanged(snapshot(DeviceStatus.missing)));
      await hold(hubOk: false);

      expect(active().single.key.subject, 'alv2');
    });

    test('a hub that never answered raises nothing', () async {
      start();
      engine.emit(DevicesChanged(snapshot(DeviceStatus.missing)));
      await hold(hubOk: false);
      expect(active(), isEmpty);

      // Found by the scan, but it never took a command.
      engine.emit(DevicesChanged(snapshot(DeviceStatus.error)));
      await hold(hubOk: false);
      expect(active(), isEmpty);
    });
  });

  test('SSD temperature falls back to the SMART composite reading', () async {
    start();
    final ssd = SsdInfo(
      controller: 'nvme0',
      model: 'Drive',
      serial: '1',
      firmware: '1',
      smart: const NvmeSmartLog(
        criticalWarning: 0,
        compositeKelvin: 360,
        availableSpare: 100,
        availableSpareThreshold: 10,
        percentageUsed: 2,
        dataUnitsRead: 0,
        dataUnitsWritten: 0,
        hostReadCommands: 0,
        hostWriteCommands: 0,
        controllerBusyMinutes: 0,
        powerCycles: 0,
        powerOnHours: 0,
        unsafeShutdowns: 0,
        mediaErrors: 0,
        errorLogEntries: 0,
        warningTempMinutes: 0,
        criticalTempMinutes: 0,
        sensorsKelvin: [0, 0, 0, 0, 0, 0, 0, 0],
      ),
    );
    engine.emit(SsdsUpdated([ssd], clock.t));
    await settle();
    expect(active(), isEmpty);

    // Evaluations every 10 s keep the 30 s hold alive; no hwmon SSD reading
    // exists, so the SMART composite temperature is used.
    for (var i = 0; i < 3; i++) {
      clock.advance(const Duration(seconds: 10));
      engine.emit(
        DevicesChanged(
          DeviceSnapshot(
            devices: const [],
            conflicts: const [],
            scannedAt: clock.t,
          ),
        ),
      );
      await settle();
    }
    final alert = active().single;
    expect(alert.key.kind, AlertKind.ssdTemperature);
    expect(alert.key.subject, 'nvme0');
    expect(alert.value, closeTo(360 - 273.15, 1e-9));
    expect(alert.threshold, 75);
  });
}
