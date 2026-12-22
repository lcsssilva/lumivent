import 'dart:async';

import 'package:lumivent/core/engine/engine_command.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../fake_engine.dart';

/// A scripted stand-in for the isolate engine: it publishes the events the
/// engine would, built directly as `EngineEvent`s (no transport models), and
/// answers the commands the UI sends the way the engine does.
///
/// The healthy script mirrors the data of the simulated backend's first cycle
/// so one set of assertions covers both sources. With [invalidCpu] the CPU
/// sensor answers an implausible value. The first events are recorded before any
/// listener exists; answers to commands are delivered on a microtask,
/// like the real engine, which answers through its port.
class ScriptedEngine extends FakeEngine {
  ScriptedEngine({this.invalidCpu = false}) {
    _emitAll();
  }

  final bool invalidCpu;

  SensorSample _sample(DateTime at) => SensorSample.checked(
    at,
    {
      if (!invalidCpu) Metrics.cpuTctl: 52,
      Metrics.cpuTccd1: 48,
      Metrics.gpuJunction: 58,
      for (var group = 1; group < 4; group++)
        Metrics.alv2Rpm(group): 1000.0 + group * 100,
    },
    alsoInvalid: [if (invalidCpu) Metrics.cpuTctl],
  );

  DevicesChanged _devices() => DevicesChanged(
    DeviceSnapshot(
      devices: const [
        DeviceInfo(
          id: 'scripted-alv2',
          kind: DeviceKind.fans,
          label: DeviceLabel.alv2Fans,
          model: 'UNI FAN AL V2',
          status: DeviceStatus.ok,
        ),
        DeviceInfo(
          id: 'scripted-board',
          kind: DeviceKind.motherboard,
          label: DeviceLabel.boardAndCase,
          model: 'Board',
          status: DeviceStatus.ok,
        ),
        DeviceInfo(
          id: 'scripted-memory',
          kind: DeviceKind.memory,
          label: DeviceLabel.memoryModules,
          model: 'DDR5',
          status: DeviceStatus.ok,
        ),
        DeviceInfo(
          id: 'scripted-gpu',
          kind: DeviceKind.gpu,
          label: DeviceLabel.graphicsCard,
          model: 'GPU',
          status: DeviceStatus.ok,
        ),
      ],
      conflicts: const [],
      scannedAt: DateTime.now(),
    ),
  );

  FansStatus _fans() => FansStatus(
    [
      for (var group = 1; group < 4; group++)
        FanGroupStatus(
          group: group,
          temp: 52.0 + group,
          rawTemp: 52.0 + group,
          targetRpm: 1000 + group * 100,
          duty: 70 + group * 5,
        ),
    ],
    hubOk: true,
    syncOff: true,
  );

  LightingStatus _lighting() => LightingStatus({
    for (final id in LightDeviceId.values)
      id: const LightOutputStatus(LightOutputState.ok),
  }, fps: 30);

  void _emitAll() {
    // Before any listener exists: the UI reads them through `lastEvent`.
    emit(_devices());
    emit(SensorsUpdated(_sample(DateTime.now())));
    emit(_lighting());
    emit(_fans());
  }

  /// Answers a command after the call returns, never reentrantly.
  void _later(EngineEvent event) => scheduleMicrotask(() => emit(event));

  @override
  void send(EngineCommand command) {
    super.send(command);
    switch (command) {
      case RequestSensorHistory():
        final now = DateTime.now();
        _later(
          SensorHistoryReplay([
            for (var i = 60; i > 0; i--)
              _sample(now.subtract(Duration(seconds: i))),
          ]),
        );
      case RescanDevices():
        _later(_devices());
      case SetFansConfig():
        _later(_fans());
      case SetArgbOff():
        _later(_lighting());
      default:
        break;
    }
  }
}
