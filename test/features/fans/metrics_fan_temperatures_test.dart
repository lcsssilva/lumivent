import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/features/fans/domain/fan_group.dart';
import 'package:lumivent/features/fans/infrastructure/metrics_fan_temperatures.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../monitoring/fake_ssds.dart';
import '../monitoring/scripted_source.dart';

void main() {
  test('an implausible sensor value reads as a missing temperature', () {
    final source = ScriptedSource({Metrics.cpuTctl: 255, Metrics.gpuEdge: 48});
    final events = <EngineEvent>[];
    final monitoring = MonitoringEngineModule(
      () => [source],
      () => FakeSsds(),
      period: const Duration(hours: 1),
      ssdPeriod: const Duration(hours: 1),
    )..start(events.add);
    addTearDown(monitoring.stop);
    final temps = MetricsFanTemperatures(() => monitoring.latest);

    expect(
      temps.read(FanTempSource.cpuTctl),
      isNull,
      reason: 'invalid like missing, so the safe-duty path applies',
    );
    expect(temps.read(FanTempSource.gpuEdge), 48);
  });
}
