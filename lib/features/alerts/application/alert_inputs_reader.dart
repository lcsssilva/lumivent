import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../devices/devices.dart'
    show DeviceInfo, DeviceKind, DeviceStatus, devicesProvider;
import '../../fans/fans.dart'
    show
        FanGroupStatus,
        fanGroupCount,
        fanStopDuty,
        fansProvider,
        fansStatusProvider;
import '../../monitoring/monitoring.dart'
    show
        GpuFanState,
        Metrics,
        SsdHealth,
        SsdInfo,
        gpuFanState,
        monitoringProvider,
        sensorsStaleProvider;
import '../domain/alert_area.dart';
import '../domain/alert_inputs.dart';
import '../domain/device_alert_input.dart';
import '../domain/fan_group_alert_input.dart';
import '../domain/ssd_alert_health.dart';
import '../domain/ssd_alert_input.dart';

/// SMART data older than this is not trusted: it is read every 60 s (every
/// 10 s while a drive lacks it), so three minutes means the reads stopped.
const ssdSmartFreshFor = Duration(minutes: 3);

/// Motherboard CPU_FAN, where the AIO pump is connected on the verified board.
final _pumpMetric = Metrics.boardFans.first.id;

/// Reads the providers the alert rules depend on and shapes them as
/// [AlertInputs] for the instant [now]. Everything the evaluator knows comes
/// through here; nothing is invented.
AlertInputs readAlertInputs(Ref ref, DateTime now) {
  final monitoring = ref.read(monitoringProvider);
  final history = monitoring.history;
  final sample = history.latest;
  final status = ref.read(fansStatusProvider);
  final fans = ref.read(fansProvider);
  final devices = ref.read(devicesProvider)?.devices ?? const <DeviceInfo>[];
  final smartFresh =
      monitoring.ssdsReadAt != null &&
      now.difference(monitoring.ssdsReadAt!) <= ssdSmartFreshFor;

  FanGroupStatus? statusOf(int group) =>
      status?.groups.where((s) => s.group == group).firstOrNull;

  final gpuFan = gpuFanState(
    rpm: sample?[Metrics.gpuFan],
    junction: sample?[Metrics.gpuJunction],
  );

  return AlertInputs(
    now: now,
    telemetryStale: ref.read(sensorsStaleProvider),
    cpuCelsius: sample?[Metrics.cpuTctl],
    gpuCelsius: sample?[Metrics.gpuJunction],
    ssds: [
      for (final ssd in monitoring.ssds ?? const <SsdInfo>[])
        _ssd(ssd, sample?[Metrics.ssdTemp(ssd.controller)], smartFresh),
    ],
    pumpRpm: sample?[_pumpMetric],
    pumpHasTurned: history.everPositive(_pumpMetric),
    fanGroups: [
      for (var g = 0; g < fanGroupCount; g++)
        if (history.seen(Metrics.alv2Rpm(g)))
          FanGroupAlertInput(
            group: g,
            name: fans[g].name,
            rpm: sample?[Metrics.alv2Rpm(g)],
            hasTurned: history.everPositive(Metrics.alv2Rpm(g)),
            // Without a duty (sensor-loss grace) nothing is known, and a hub
            // that refused the packets proves nothing either way.
            commanded: status == null || !status.hubOk
                ? null
                : _commanded(statusOf(g)?.duty),
            failsafe: statusOf(g)?.failsafe,
          ),
    ],
    gpuFanStoppedHot: switch (gpuFan) {
      GpuFanState.unknown => null,
      GpuFanState.stoppedHot => true,
      _ => false,
    },
    devices: [
      for (final d in devices)
        DeviceAlertInput(
          id: d.id,
          name: d.model.isEmpty ? d.id : d.model,
          connected: d.status == DeviceStatus.ok,
          area: _areaOf(d.kind),
        ),
    ],
    fanHubAnswers: status?.hubOk,
  );
}

/// Whether [duty] asks the fan to turn; `null` when the loop sent none.
bool? _commanded(int? duty) => duty == null ? null : duty > fanStopDuty;

SsdAlertInput _ssd(SsdInfo ssd, double? hwmonCelsius, bool smartFresh) {
  final smart = smartFresh ? ssd.smart : null;
  return SsdAlertInput(
    controller: ssd.controller,
    name: ssd.model.isEmpty ? ssd.controller : ssd.model,
    celsius: hwmonCelsius ?? smart?.compositeCelsius,
    health: switch (smart?.health) {
      null => null,
      SsdHealth.good => SsdAlertHealth.good,
      SsdHealth.caution => SsdAlertHealth.caution,
      SsdHealth.bad => SsdAlertHealth.bad,
    },
    hasCriticalWarning: smart == null ? null : smart.criticalWarning != 0,
  );
}

AlertArea _areaOf(DeviceKind kind) => switch (kind) {
  DeviceKind.fans => AlertArea.fanHub,
  DeviceKind.motherboard => AlertArea.motherboard,
  DeviceKind.memory => AlertArea.memory,
  DeviceKind.gpu => AlertArea.gpu,
};
