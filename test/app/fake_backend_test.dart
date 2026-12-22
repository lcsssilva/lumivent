import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/fake_backend.dart';
import 'package:lumivent/app/backend/fake_scenario.dart';
import 'package:lumivent/app/backend/fake_scenario_profile.dart';
import 'package:lumivent/app/backend/fake_telemetry_source.dart';
import 'package:lumivent/app/backend/fans_mapping.dart';
import 'package:lumivent/app/backend/lighting_mapping.dart';
import 'package:lumivent/app/backend/ssd_mapping.dart';
import 'package:lumivent/core/backend/codecs/fans_telemetry_codec.dart';
import 'package:lumivent/core/backend/codecs/lighting_telemetry_codec.dart';
import 'package:lumivent/core/backend/codecs/nvme_health_codec.dart';
import 'package:lumivent/core/backend/command_result.dart';
import 'package:lumivent/core/backend/sensor_reading.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/core/engine/engine_stopped.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  FakeBackend start(FakeScenario scenario) {
    final backend = FakeBackend(scenario);
    addTearDown(backend.shutdown);
    return backend;
  }

  test('a disconnected scenario lists devices that support nothing', () {
    final backend = start(FakeScenario.noDevices);
    final devices = backend.lastEvent<DevicesChanged>()!.snapshot.devices;
    expect(devices, hasLength(4));
    for (final d in devices) {
      expect(d.status, DeviceStatus.missing);
      expect(d.capabilities, isNotEmpty);
      expect(DeviceCapability.values.any(d.supports), isFalse);
    }
  });

  test('the connected scenario reports healthy devices and sensors', () {
    final backend = start(FakeScenario.allConnected);
    final devices = backend.lastEvent<DevicesChanged>()!.snapshot;
    expect(devices.devices, hasLength(4));
    expect(devices.devices.every((d) => d.status == DeviceStatus.ok), isTrue);
    expect(devices.devices.map((d) => d.kind), DeviceKind.values);
    final hub = devices.devices.first;
    expect(hub.supports(DeviceCapability.fanControl), isTrue);
    expect(hub.supports(DeviceCapability.hardwareEffects), isTrue);
    final memory = devices.devices.singleWhere(
      (d) => d.kind == DeviceKind.memory,
    );
    expect(memory.capabilities, {DeviceCapability.lighting});

    final sample = backend.lastEvent<SensorsUpdated>()!.sample;
    expect(sample[Metrics.cpuTctl], isNotNull);
    expect(sample[Metrics.gpuJunction], isNotNull);

    final lighting = backend.lastEvent<LightingStatus>()!;
    expect(
      lighting.devices.values.every((s) => s.state == LightOutputState.ok),
      isTrue,
    );

    final fans = backend.lastEvent<FansStatus>()!;
    expect(fans.hubOk, isTrue);
    expect(fans.groups, hasLength(3));
  });

  test('the history request replays old readings', () async {
    final backend = start(FakeScenario.allConnected);
    final replay = backend.events
        .where((e) => e is SensorHistoryReplay)
        .cast<SensorHistoryReplay>()
        .first;
    backend.send(const RequestSensorHistory());
    final samples = (await replay).samples;
    expect(samples, hasLength(60));
    expect(samples.last[Metrics.cpuTctl], isNotNull);
  });

  test('the trend is about an hour of buckets with the live metrics', () async {
    final backend = start(FakeScenario.allConnected);
    final replay = backend.events
        .where((e) => e is SensorTrendReplay)
        .cast<SensorTrendReplay>()
        .first;
    backend.send(const RequestSensorTrend());
    final trend = (await replay).trend;

    expect(backend.results.last.command, 'requestSensorTrend');
    expect(backend.results.last.isOk, isTrue);
    expect(trend.closed, hasLength(SensorTrend.capacity));
    final stats = trend.statsOf(Metrics.cpuTctl, const Duration(hours: 1))!;
    expect(stats.min, lessThan(stats.max));
    expect(stats.count, greaterThan(3000));
    expect(
      trend.end!.difference(DateTime.now()).abs(),
      lessThan(const Duration(seconds: 12)),
    );
  });

  test('a scenario without readable sensors has no trend values', () async {
    final backend = start(FakeScenario.sensorWithoutReading);
    final replay = backend.events
        .where((e) => e is SensorTrendReplay)
        .cast<SensorTrendReplay>()
        .first;
    backend.send(const RequestSensorTrend());
    final trend = (await replay).trend;
    expect(trend.statsOf(Metrics.cpuTctl, const Duration(hours: 1)), isNull);
  });

  test('sensorWithoutReading has no values instead of zeros', () {
    final backend = start(FakeScenario.sensorWithoutReading);
    final sample = backend.lastEvent<SensorsUpdated>()!.sample;
    expect(sample.values, isEmpty);
    expect(sample[Metrics.cpuTctl], isNull);
  });

  test(
    'invalidReading reports the CPU sensor as invalid, not as 255',
    () async {
      final backend = start(FakeScenario.invalidReading);
      final sample = backend.lastEvent<SensorsUpdated>()!.sample;
      expect(sample[Metrics.cpuTctl], isNull);
      expect(sample.isInvalid(Metrics.cpuTctl), isTrue);
      expect(sample[Metrics.cpuTccd1], isNotNull, reason: 'others stay valid');

      final replay = backend.events
          .where((e) => e is SensorHistoryReplay)
          .cast<SensorHistoryReplay>()
          .first;
      backend.send(const RequestSensorHistory());
      expect((await replay).samples.last.isInvalid(Metrics.cpuTctl), isTrue);
    },
  );

  test('telemetryStalled publishes one sample and then stops', () async {
    final backend = FakeBackend(
      FakeScenario.telemetryStalled,
      period: const Duration(milliseconds: 10),
    );
    addTearDown(backend.shutdown);
    var updates = 0;
    backend.events.listen((e) {
      if (e is SensorsUpdated) updates++;
    });
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(updates, 1);
    expect(
      backend.lastEvent<SensorsUpdated>()!.sample[Metrics.cpuTctl],
      isNotNull,
    );
  });

  test('fanStopped is 0 RPM, not a missing reading', () {
    final backend = start(FakeScenario.fanStopped);
    final fans = backend.lastEvent<FansStatus>()!;
    expect(fans.groups.every((g) => g.targetRpm == 0), isTrue);
    expect(fans.groups.every((g) => g.duty == fanStopDuty), isTrue);
    final sample = backend.lastEvent<SensorsUpdated>()!.sample;
    expect(sample[Metrics.gpuFan], 0);
  });

  test('alertsFiring reports hot readings and a stopped hot GPU fan', () {
    final backend = start(FakeScenario.alertsFiring);
    final sample = backend.lastEvent<SensorsUpdated>()!.sample;
    expect(sample[Metrics.cpuTctl], 99);
    expect(sample[Metrics.gpuJunction], 108);
    expect(sample[Metrics.ssdTemp(FakeTelemetrySource.nvme)], 80);
    expect(sample[Metrics.gpuFan], 0);
  });

  test('a configuration command is pending, then sent', () async {
    final backend = FakeBackend(
      FakeScenario.allConnected,
      deliveryDelay: const Duration(milliseconds: 20),
    );
    addTearDown(backend.shutdown);
    List<LightOutputDelivery> deliveries() => [
      for (final s in backend.lastEvent<LightingStatus>()!.devices.values)
        s.delivery,
    ];
    // Nothing to apply yet: the simulated devices start in sync.
    expect(deliveries().toSet(), {LightOutputDelivery.sent});

    backend.send(SetLightingConfig(LightingConfig(brightness: .5)));
    expect(backend.results.last.isOk, isTrue);
    expect(deliveries().toSet(), {LightOutputDelivery.pending});

    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(deliveries().toSet(), {LightOutputDelivery.sent});
  });

  test('a refused RGB command never reports sent', () async {
    final backend = FakeBackend(
      FakeScenario.rgbCommandFailure,
      deliveryDelay: const Duration(milliseconds: 20),
    );
    addTearDown(backend.shutdown);
    backend.send(SetLightingConfig(LightingConfig(brightness: .5)));
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final status = backend.lastEvent<LightingStatus>()!;
    expect(
      status.devices.values.every(
        (s) =>
            s.state == LightOutputState.unavailable &&
            s.delivery == LightOutputDelivery.pending,
      ),
      isTrue,
    );
  });

  test('a refused RGB command is reported and visible in the status', () {
    final backend = start(FakeScenario.rgbCommandFailure);
    backend.send(const SetArgbOff(false));
    expect(backend.results.last.command, 'setArgbOff');
    expect(backend.results.last.error, CommandError.rejected);
    final status = backend.lastEvent<LightingStatus>()!;
    expect(
      status.devices.values.any((s) => s.state == LightOutputState.unavailable),
      isTrue,
    );
  });

  test('a refused fan command marks the hub as failed', () {
    final backend = start(FakeScenario.fanCommandFailure);
    backend.send(SetFansConfig(FansConfig.defaults()));
    expect(backend.results.last.error, CommandError.unavailable);
    final status = backend.lastEvent<FansStatus>()!;
    expect(status.hubOk, isFalse);
    // The sync check is about init, which succeeded; a refused write is not
    // another meaning for it.
    expect(status.syncOff, isTrue);
  });

  test('commands fail when the device they need is disconnected', () {
    final backend = start(FakeScenario.noDevices);
    backend
      ..send(SetFansConfig(FansConfig.defaults()))
      ..send(const IdentifyFanGroup(1))
      ..send(const SetLightingFps(30))
      ..send(const SetArgbOff(true));

    expect(
      backend.results.map((r) => r.error),
      everyElement(CommandError.disconnected),
    );
    expect(backend.results.map((r) => r.command), [
      'setFansConfig',
      'identifyFanGroup',
      'setLightingFps',
      'setArgbOff',
    ]);
  });

  test('unreadable sensors leave the fan groups untouched', () {
    final backend = start(FakeScenario.sensorWithoutReading);
    final groups = backend.lastEvent<FansStatus>()!.groups;
    expect(groups, isNotEmpty);
    expect(groups.every((g) => g.temp == null), isTrue);
    expect(groups.every((g) => g.rawTemp == null), isTrue);
    expect(groups.every((g) => g.targetRpm == null), isTrue);
    expect(groups.every((g) => g.duty == null), isTrue);
  });

  test('the unavailable backend stays silent and times out commands', () {
    final backend = start(FakeScenario.backendUnavailable);
    expect(backend.lastEvent<DevicesChanged>(), isNull);
    expect(backend.lastEvent<SensorsUpdated>(), isNull);
    expect(backend.lastEvent<LightingStatus>(), isNull);

    backend.send(const RequestSensorHistory());
    expect(backend.results.last.command, 'requestSensorHistory');
    expect(backend.results.last.error, CommandError.timeout);
    expect(backend.lastEvent<SensorHistoryReplay>(), isNull);

    backend.send(const RequestSensorTrend());
    expect(backend.results.last.command, 'requestSensorTrend');
    expect(backend.results.last.error, CommandError.timeout);
    expect(backend.lastEvent<SensorTrendReplay>(), isNull);
  });

  test('each command is reported under its own name', () {
    final backend = start(FakeScenario.allConnected);
    backend
      ..send(const SetLightingFps(60))
      ..send(const RescanDevices())
      ..send(const RequestSensorTrend());
    expect(
      backend.results.map((r) => r.command),
      containsAll(<String>[
        'setLightingFps',
        'rescanDevices',
        'requestSensorTrend',
      ]),
    );
    expect(backend.results.every((r) => r.isOk), isTrue);
  });

  test('events are delivered asynchronously, never inside send', () async {
    final backend = start(FakeScenario.allConnected);
    final received = <EngineEvent>[];
    final subscription = backend.events.listen(received.add);
    addTearDown(subscription.cancel);

    backend.send(const SetLightingFps(60));
    // Late subscribers still see the last event immediately.
    expect(backend.lastEvent<LightingStatus>(), isNotNull);
    expect(received, isEmpty);

    await Future<void>.delayed(Duration.zero);
    expect(received, isNotEmpty);
    expect(received.whereType<LightingStatus>(), isNotEmpty);
  });

  test('shutdown is idempotent and closes the event stream once', () async {
    final backend = FakeBackend(FakeScenario.allConnected);
    final stopped = <EngineEvent>[];
    final subscription = backend.events.listen(stopped.add);
    addTearDown(subscription.cancel);

    await Future.wait([backend.shutdown(), backend.shutdown()]);
    await backend.shutdown();

    expect(stopped.whereType<EngineStopped>(), hasLength(1));
  });

  test('the reconnect scenario comes back after ten seconds', () {
    final profile = FakeScenarioProfile.of(FakeScenario.recoveryAfterReconnect);
    expect(profile.devicesConnected, isFalse);
    expect(profile.reconnectAfter, const Duration(seconds: 10));
    expect(profile.recovered.devicesConnected, isTrue);
  });

  test('scenario names are the stable environment values', () {
    expect(fakeScenarioByName('gpuUnavailable'), FakeScenario.gpuUnavailable);
    expect(fakeScenarioByName('made-up'), FakeScenario.allConnected);
    expect(fakeScenarioByName(null), FakeScenario.allConnected);
  });

  group('alert scenarios produce the raw data the alert rules read', () {
    double? valueOf(List<SensorReading> readings, String id) =>
        readings.singleWhere((r) => r.id == id).value;

    FakeTelemetrySource sourceOf(FakeScenario scenario) =>
        FakeTelemetrySource(FakeScenarioProfile.of(scenario));

    final now = DateTime(2026, 1, 1);
    final pump = Metrics.boardFans.first.id;
    const stop = FakeTelemetrySource.samplesBeforeStop;

    test('the pump turns for five samples, then reads 0 rpm', () {
      final source = sourceOf(FakeScenario.pumpStopped);
      expect(valueOf(source.readings(0, now), pump), 2200);
      expect(valueOf(source.readings(stop - 1, now), pump), 2200);
      expect(valueOf(source.readings(stop, now), pump), 0);
      expect(
        valueOf(sourceOf(FakeScenario.allConnected).readings(stop, now), pump),
        2200,
      );
    });

    test('hub group 2 stops while the hub still commands it', () {
      final source = sourceOf(FakeScenario.hubFanStopped);
      final rpm = Metrics.alv2Rpm(2);
      expect(valueOf(source.readings(0, now), rpm), greaterThan(0));
      expect(valueOf(source.readings(stop, now), rpm), 0);
      expect(
        valueOf(source.readings(stop, now), Metrics.alv2Rpm(1)),
        greaterThan(0),
      );

      final fans = start(FakeScenario.hubFanStopped).lastEvent<FansStatus>()!;
      expect(fans.hubOk, isTrue);
      expect(fans.groups.singleWhere((g) => g.group == 2).duty, greaterThan(0));
    });

    test('hub group 1 reports the failsafe with the safe duty', () {
      final fans = start(FakeScenario.fanFailsafe).lastEvent<FansStatus>()!;
      final failsafe = fans.groups.singleWhere((g) => g.group == 1);
      expect(failsafe.failsafe, isTrue);
      expect(failsafe.duty, FansConfig.defaults()[1].exitDuty(null));
      expect(failsafe.temp, isNull);
      expect(failsafe.rawTemp, isNull);
      expect(
        fans.groups.where((g) => g.group != 1).any((g) => g.failsafe),
        isFalse,
      );
    });

    test('a wearing SSD is in caution without a critical warning', () {
      final backend = start(FakeScenario.ssdWearing);
      final smart = backend.lastEvent<SsdsUpdated>()!.ssds.single.smart!;
      expect(smart.health, SsdHealth.caution);
      expect(smart.criticalWarning, 0);
    });

    test('a failing SSD is bad with the available-spare warning', () {
      final backend = start(FakeScenario.ssdFailing);
      final smart = backend.lastEvent<SsdsUpdated>()!.ssds.single.smart!;
      expect(smart.health, SsdHealth.bad);
      expect(smart.availableSpare, lessThan(smart.availableSpareThreshold));
      expect(smart.criticalWarning & 0x01, 1);
    });

    test('the GPU goes missing after the delay and stays missing', () async {
      final backend = FakeBackend(
        FakeScenario.deviceLost,
        period: const Duration(hours: 1),
        gpuLossDelay: const Duration(milliseconds: 20),
      );
      addTearDown(backend.shutdown);
      DeviceInfo gpu() => backend
          .lastEvent<DevicesChanged>()!
          .snapshot
          .devices
          .singleWhere((d) => d.kind == DeviceKind.gpu);
      expect(gpu().status, DeviceStatus.ok);

      await Future<void>.delayed(const Duration(milliseconds: 100));
      final snapshot = backend.lastEvent<DevicesChanged>()!.snapshot;
      expect(gpu().status, DeviceStatus.missing);
      expect(
        snapshot.devices
            .where((d) => d.kind != DeviceKind.gpu)
            .every((d) => d.status == DeviceStatus.ok),
        isTrue,
      );
      expect(
        backend.lastEvent<LightingStatus>()!.devices[LightDeviceId.gpu]!.state,
        LightOutputState.unavailable,
      );
      expect(
        backend.lastEvent<SensorsUpdated>()!.sample[Metrics.gpuJunction],
        isNull,
      );
    });
  });

  group('statuses go through the transport models', () {
    test('fans status equals the converted wire document', () {
      final backend = start(FakeScenario.allConnected);
      final event = backend.lastEvent<FansStatus>()!;
      final wire = encodeFansTelemetry(fansTelemetryOf(event));
      final back = fansStatusFrom(decodeFansTelemetry(wire)!);
      expect(back.hubOk, event.hubOk);
      expect(back.syncOff, isTrue);
      expect(back.groups.map((g) => g.group), [1, 2, 3]);
      expect(back.groups.first.duty, 75);
      expect(back.groups.first.targetRpm, 1100);
      expect(back.groups.first.temp, 53);
      expect(back.groups.first.failsafe, isFalse);
    });

    test('a stopped hub reports no groups and hubOk false', () {
      final backend = start(FakeScenario.noDevices);
      final fans = backend.lastEvent<FansStatus>()!;
      expect(fans.groups, isEmpty);
      expect(fans.hubOk, isFalse);
    });

    test('lighting status covers every device and survives the wire', () {
      final backend = start(FakeScenario.gpuUnavailable);
      final event = backend.lastEvent<LightingStatus>()!;
      expect(event.devices.keys, LightDeviceId.values);
      final back = lightingStatusFrom(
        decodeLightingTelemetry(
          encodeLightingTelemetry(lightingTelemetryOf(event)),
        )!,
      );
      expect(back.devices, event.devices);
      expect(back.devices[LightDeviceId.gpu]!.issue, LightOutputIssue.gpu);
      expect(back.devices[LightDeviceId.chassis]!.state, LightOutputState.ok);
      expect(back.fps, event.fps);
    });

    test(
      'ssds come from the NVMe inventory with the fault when unreadable',
      () {
        final readable = start(FakeScenario.allConnected);
        final ok = readable.lastEvent<SsdsUpdated>()!.ssds.single;
        expect(ok.smart!.compositeKelvin, 311);
        expect(ok.smartError, isNull);

        final blind = start(FakeScenario.sensorWithoutReading);
        final bad = blind.lastEvent<SsdsUpdated>()!.ssds.single;
        expect(bad.smart, isNull);
        expect(bad.smartError!.kind, SsdErrorKind.helperMissing);
        final wire = encodeNvmeInventory(
          nvmeInventoryOf(blind.lastEvent<SsdsUpdated>()!),
        );
        expect(decodeNvmeInventory(wire)!.ssds.single.smart, isNull);
      },
    );
  });
}
