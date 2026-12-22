import 'dart:async';
import 'dart:math' as math;

import 'package:lumivent/core/engine/engine_command.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../fake_engine.dart';
import '../features/monitoring/smart_fixture.dart';

/// Deterministic engine for golden tests: every event is built from fixed
/// timestamps and values, so rendering never depends on the wall clock or the
/// simulated backend's timers.
class GoldenEngine extends FakeEngine {
  GoldenEngine() {
    emit(DevicesChanged(_devices));
    emit(SsdsUpdated([_ssd], now));
    emit(_lighting);
    emit(_fans);
    emit(SensorsUpdated(_sample(now)));
  }

  /// Fixed instant used by every event, replay, and test clock.
  static final DateTime now = DateTime(2026, 12, 20, 12);

  static const _gib = 1 << 30;

  static final _devices = DeviceSnapshot(
    devices: const [
      DeviceInfo(
        id: 'golden-alv2',
        kind: DeviceKind.fans,
        label: DeviceLabel.alv2Fans,
        model: 'Lian Li UNI FAN AL V2',
        status: DeviceStatus.ok,
        detail: 'firmware v0.4 · /dev/hidraw8',
        capabilities: {DeviceCapability.fanControl, DeviceCapability.lighting},
      ),
      DeviceInfo(
        id: 'golden-board',
        kind: DeviceKind.motherboard,
        label: DeviceLabel.boardAndCase,
        model: 'B650E AORUS MASTER',
        status: DeviceStatus.ok,
        detail: 'IT8689E · IT8792E',
      ),
      DeviceInfo(
        id: 'golden-memory',
        kind: DeviceKind.memory,
        label: DeviceLabel.memoryModules,
        model: '2 × 16 GB DDR5-6000',
        status: DeviceStatus.ok,
        detail: 'SPD5118',
      ),
      DeviceInfo(
        id: 'golden-gpu',
        kind: DeviceKind.gpu,
        label: DeviceLabel.graphicsCard,
        model: 'Gigabyte RX 9060 XT',
        status: DeviceStatus.ok,
        detail: 'amdgpu',
      ),
    ],
    conflicts: const [],
    scannedAt: now,
  );

  static final _ssd = SsdInfo(
    controller: 'nvme0',
    model: 'WD_BLACK SN850X 2TB',
    serial: 'GOLDEN0000000001',
    firmware: '620311WD',
    capacityBytes: 2 * 1024 * 1024 * 1024 * 1024,
    smart: smartLog(percentageUsed: 3, dataUnitsWritten: 24218750),
  );

  static final _lighting = LightingStatus({
    for (final id in LightDeviceId.values)
      id: const LightOutputStatus(
        LightOutputState.ok,
        delivery: LightOutputDelivery.sent,
      ),
  }, fps: 30);

  static final _fans = FansStatus(
    [
      for (var group = 0; group < fanGroupCount; group++)
        FanGroupStatus(
          group: group,
          temp: 52.0 + group * .5,
          rawTemp: 52.0 + group * .5,
          targetRpm: 900 + group * 100,
          duty: 62 + group * 4,
        ),
    ],
    hubOk: true,
    syncOff: true,
  );

  /// Slow sine of the time relative to [now]: replays and the current reading
  /// agree at any instant, and the value at [now] is the base value.
  static SensorSample _sample(DateTime at) {
    final seconds = at.difference(now).inSeconds;
    final wave = 3 * math.sin(2 * math.pi * seconds / 120);
    final values = <String, double>{
      Metrics.cpuTctl: 52.0 + wave * .4,
      Metrics.cpuTccd1: 48.0 + wave * .3,
      Metrics.cpuUsage: 30.0 + wave * 2,
      Metrics.cpuClock: 4200.0 + wave * 40,
      Metrics.gpuJunction: 61.0 + wave * .5,
      Metrics.gpuEdge: 55.0 + wave * .4,
      Metrics.gpuUsage: 12.0 + wave,
      Metrics.gpuClock: 1800.0,
      Metrics.gpuPower: 80.0 + wave * 2,
      Metrics.gpuFan: 1400.0,
      Metrics.gpuVramUsed: 2.5 * _gib,
      Metrics.gpuVramTotal: 16.0 * _gib,
      Metrics.memUsed: 8.0 * _gib,
      Metrics.memTotal: 32.0 * _gib,
      Metrics.dimmTemp(1): 38.0,
      Metrics.dimmTemp(2): 39.0,
      Metrics.boardSystem1: 34.0,
      Metrics.boardPch: 42.0,
      Metrics.boardVrm: 46.0,
      Metrics.boardFans.first.id: 2700.0,
      Metrics.boardFans[1].id: 850.0,
      for (var group = 0; group < fanGroupCount; group++)
        Metrics.alv2Rpm(group): 900.0 + group * 100 + wave * 5,
      Metrics.ssdTemp('nvme0'): 41.0,
    };
    return SensorSample.checked(at, {
      for (final MapEntry(:key, :value) in values.entries)
        key: (value * 100).roundToDouble() / 100,
    });
  }

  List<SensorSample> _history() => [
    for (var i = 0; i < 60; i++)
      _sample(now.subtract(Duration(seconds: 59 - i))),
  ];

  SensorTrend _trend() {
    var trend = const SensorTrend();
    for (var i = 0; i < 30; i++) {
      trend = trend.added(
        _sample(now.subtract(Duration(seconds: 290 - i * 10))),
      );
    }
    return trend;
  }

  void _later(EngineEvent event) => scheduleMicrotask(() => emit(event));

  @override
  void send(EngineCommand command) {
    super.send(command);
    switch (command) {
      case RequestSensorHistory():
        _later(SensorHistoryReplay(_history()));
      case RequestSensorTrend():
        _later(SensorTrendReplay(_trend()));
      default:
        break;
    }
  }
}
