import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/alerts/domain/alert_area.dart';
import 'package:lumivent/features/alerts/domain/alert_changes.dart';
import 'package:lumivent/features/alerts/domain/alert_evaluator.dart';
import 'package:lumivent/features/alerts/domain/alert_inputs.dart';
import 'package:lumivent/features/alerts/domain/alert_kind.dart';
import 'package:lumivent/features/alerts/domain/alert_severity.dart';
import 'package:lumivent/features/alerts/domain/alerts_config.dart';
import 'package:lumivent/features/alerts/domain/device_alert_input.dart';
import 'package:lumivent/features/alerts/domain/fan_group_alert_input.dart';
import 'package:lumivent/features/alerts/domain/ssd_alert_health.dart';
import 'package:lumivent/features/alerts/domain/ssd_alert_input.dart';

final _t0 = DateTime(2026, 1, 1, 12);

AlertInputs _inputs(
  DateTime now, {
  bool stale = false,
  double? cpu,
  double? gpu,
  List<SsdAlertInput> ssds = const [],
  double? pump,
  bool pumpHasTurned = false,
  List<FanGroupAlertInput> groups = const [],
  bool? gpuFanHot,
  List<DeviceAlertInput> devices = const [],
}) => AlertInputs(
  now: now,
  telemetryStale: stale,
  cpuCelsius: cpu,
  gpuCelsius: gpu,
  ssds: ssds,
  pumpRpm: pump,
  pumpHasTurned: pumpHasTurned,
  fanGroups: groups,
  gpuFanStoppedHot: gpuFanHot,
  devices: devices,
);

AlertChanges _eval(
  AlertEvaluator evaluator,
  DateTime at, {
  AlertsConfig config = const AlertsConfig(),
  bool stale = false,
  double? cpu,
  double? gpu,
  List<SsdAlertInput> ssds = const [],
  double? pump,
  bool pumpHasTurned = false,
  List<FanGroupAlertInput> groups = const [],
  bool? gpuFanHot,
  List<DeviceAlertInput> devices = const [],
}) => evaluator.evaluate(
  _inputs(
    at,
    stale: stale,
    cpu: cpu,
    gpu: gpu,
    ssds: ssds,
    pump: pump,
    pumpHasTurned: pumpHasTurned,
    groups: groups,
    gpuFanHot: gpuFanHot,
    devices: devices,
  ),
  config,
);

FanGroupAlertInput _group({
  int group = 1,
  String name = 'Front',
  double? rpm,
  bool hasTurned = false,
  bool? commanded,
  bool? failsafe,
}) => FanGroupAlertInput(
  group: group,
  name: name,
  rpm: rpm,
  hasTurned: hasTurned,
  commanded: commanded,
  failsafe: failsafe,
);

DeviceAlertInput _device({bool connected = true}) => DeviceAlertInput(
  id: 'gpu',
  name: 'RX 9060 XT',
  connected: connected,
  area: AlertArea.gpu,
);

void main() {
  group('temperature thresholds', () {
    test('CPU limit holds 30 s, then fires once', () {
      final e = AlertEvaluator();
      var changes = _eval(e, _t0, cpu: 96);
      expect(changes.active, isEmpty);
      expect(changes.fired, isEmpty);
      expect(changes.nextDeadline, _t0.add(const Duration(seconds: 30)));

      // Evaluations keep coming at least every maxGap while a hold is pending.
      _eval(e, _t0.add(const Duration(seconds: 10)), cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 20)), cpu: 96);
      changes = _eval(e, _t0.add(const Duration(seconds: 29)), cpu: 96);
      expect(changes.fired, isEmpty);

      changes = _eval(e, _t0.add(const Duration(seconds: 30)), cpu: 97);
      expect(changes.fired, hasLength(1));
      final alert = changes.fired.single;
      expect(alert.key.kind, AlertKind.cpuTemperature);
      expect(alert.severity, AlertSeverity.critical);
      expect(alert.area, AlertArea.cpu);
      expect(alert.since, _t0.add(const Duration(seconds: 30)));
      expect(alert.value, 97);
      expect(alert.threshold, 95);
      expect(changes.active, [alert]);
      expect(changes.nextDeadline, isNull);

      changes = _eval(e, _t0.add(const Duration(seconds: 31)), cpu: 97);
      expect(changes.fired, isEmpty, reason: 'an active alert fires once');
      expect(changes.active.single.value, 97);
    });

    test('hysteresis keeps a hovering reading from flapping', () {
      final e = AlertEvaluator();
      final fired = _t0.add(const Duration(seconds: 30));
      _eval(e, _t0, cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 10)), cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 20)), cpu: 96);
      _eval(e, fired, cpu: 96);

      // 93 °C is below the limit but inside the 3 °C band: neutral.
      var changes = _eval(e, fired.add(const Duration(seconds: 1)), cpu: 93);
      expect(changes.resolved, isEmpty);
      expect(changes.active, hasLength(1));

      // Below 92 °C it recovers and clears after 5 s.
      final clearAt = fired.add(const Duration(seconds: 2));
      changes = _eval(e, clearAt, cpu: 91);
      expect(changes.resolved, isEmpty);
      expect(changes.nextDeadline, clearAt.add(const Duration(seconds: 5)));
      changes = _eval(e, clearAt.add(const Duration(seconds: 4)), cpu: 91);
      expect(changes.resolved, isEmpty);
      changes = _eval(e, clearAt.add(const Duration(seconds: 5)), cpu: 91);
      expect(changes.resolved, hasLength(1));
      expect(changes.active, isEmpty);
    });

    test('a missing reading neither starts nor clears an alert', () {
      final e = AlertEvaluator();
      var changes = _eval(e, _t0, cpu: null);
      expect(changes.active, isEmpty);
      expect(changes.nextDeadline, isNull);

      final fired = _t0.add(const Duration(seconds: 30));
      _eval(e, _t0, cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 10)), cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 20)), cpu: 96);
      _eval(e, fired, cpu: 96);
      changes = _eval(e, fired.add(const Duration(seconds: 1)), cpu: null);
      expect(changes.resolved, isEmpty);
      expect(changes.active, hasLength(1));
    });

    test('a disabled threshold is not judged and resolves an active one', () {
      final e = AlertEvaluator();
      final fired = _t0.add(const Duration(seconds: 30));
      _eval(e, _t0, cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 10)), cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 20)), cpu: 96);
      _eval(e, fired, cpu: 96);
      final off = const AlertsConfig().withThreshold(
        AlertKind.cpuTemperature,
        enabled: false,
      );
      final changes = _eval(
        e,
        fired.add(const Duration(seconds: 1)),
        config: off,
        cpu: 96,
      );
      expect(changes.resolved, hasLength(1));
      expect(changes.active, isEmpty);
    });

    test('a gap longer than maxGap restarts a pending hold', () {
      final e = AlertEvaluator();
      _eval(e, _t0, cpu: 96);
      // 11 s without evaluations: not counted as held time.
      var changes = _eval(e, _t0.add(const Duration(seconds: 11)), cpu: 96);
      expect(changes.fired, isEmpty);
      expect(changes.nextDeadline, _t0.add(const Duration(seconds: 41)));
      _eval(e, _t0.add(const Duration(seconds: 20)), cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 30)), cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 40)), cpu: 96);
      changes = _eval(e, _t0.add(const Duration(seconds: 41)), cpu: 96);
      expect(changes.fired, hasLength(1));
    });

    test('the GPU hotspot and SSD thresholds use their own limits', () {
      final e = AlertEvaluator();
      final config = const AlertsConfig();
      final hotSsd = [_ssd('nvme0', 'Drive', celsius: 76)];
      _eval(e, _t0, gpu: 106, ssds: hotSsd);
      _eval(e, _t0.add(const Duration(seconds: 10)), gpu: 106, ssds: hotSsd);
      _eval(e, _t0.add(const Duration(seconds: 20)), gpu: 106, ssds: hotSsd);
      final changes = _eval(
        e,
        _t0.add(const Duration(seconds: 30)),
        gpu: 106,
        ssds: hotSsd,
      );
      expect(changes.fired, hasLength(2));
      final gpu = changes.fired.singleWhere(
        (a) => a.key.kind == AlertKind.gpuTemperature,
      );
      expect(gpu.severity, AlertSeverity.critical);
      expect(gpu.area, AlertArea.gpu);
      final ssd = changes.fired.singleWhere(
        (a) => a.key.kind == AlertKind.ssdTemperature,
      );
      expect(ssd.severity, AlertSeverity.warning);
      expect(ssd.area, AlertArea.storage);
      expect(ssd.key.subject, 'nvme0');
      expect(ssd.subjectName, 'Drive');
      expect(ssd.threshold, config.ssd.celsius);
    });
  });

  group('fans and pump', () {
    test('a commanded hub group that turned and stopped fires in 10 s', () {
      final e = AlertEvaluator();
      _eval(
        e,
        _t0,
        groups: [_group(rpm: 1000, hasTurned: true, commanded: true)],
      );
      var changes = _eval(
        e,
        _t0.add(const Duration(seconds: 1)),
        groups: [_group(rpm: 0, hasTurned: true, commanded: true)],
      );
      expect(changes.active, isEmpty);
      changes = _eval(
        e,
        _t0.add(const Duration(seconds: 11)),
        groups: [_group(rpm: 0, hasTurned: true, commanded: true)],
      );
      final alert = changes.fired.single;
      expect(alert.key.kind, AlertKind.fanStopped);
      expect(alert.key.subject, '1');
      expect(alert.severity, AlertSeverity.warning);
      expect(alert.area, AlertArea.cooling);
      expect(alert.subjectName, 'Front');
    });

    test('a deliberately stopped or unknown group is not an alert', () {
      final e = AlertEvaluator();
      // Stop duty: the start/stop feature stopped the group on purpose.
      final deliberate = _eval(
        e,
        _t0,
        groups: [_group(rpm: 0, hasTurned: true, commanded: false)],
      );
      expect(deliberate.active, isEmpty);
      expect(deliberate.nextDeadline, isNull);
      // No fan loop status: nothing commands it, nothing proves a fault.
      final unknown = _eval(
        e,
        _t0.add(const Duration(seconds: 1)),
        groups: [_group(rpm: 0, hasTurned: true, commanded: null)],
      );
      expect(unknown.active, isEmpty);
      // Never turned in this session: not an alert.
      final never = _eval(
        e,
        _t0.add(const Duration(seconds: 2)),
        groups: [_group(rpm: 0, hasTurned: false, commanded: true)],
      );
      expect(never.active, isEmpty);
    });

    test('the pump fires critical 10 s after it stops turning', () {
      final e = AlertEvaluator();
      _eval(e, _t0, pump: 2200);
      _eval(e, _t0.add(const Duration(seconds: 1)), pump: 0);
      final changes = _eval(e, _t0.add(const Duration(seconds: 11)), pump: 0);
      final alert = changes.fired.single;
      expect(alert.key.kind, AlertKind.pumpStopped);
      expect(alert.severity, AlertSeverity.critical);
      expect(alert.area, AlertArea.cooling);
      expect(alert.value, 0);
    });

    test('a pump that never turned reads neutral, not stopped', () {
      final e = AlertEvaluator();
      final changes = _eval(e, _t0, pump: 0, pumpHasTurned: false);
      expect(changes.active, isEmpty);
      expect(changes.nextDeadline, isNull);
    });

    test('the GPU fan stopped while hot fires critical', () {
      final e = AlertEvaluator();
      _eval(e, _t0, gpuFanHot: false);
      _eval(e, _t0.add(const Duration(seconds: 1)), gpuFanHot: true);
      final changes = _eval(
        e,
        _t0.add(const Duration(seconds: 11)),
        gpuFanHot: true,
      );
      final alert = changes.fired.single;
      expect(alert.key.kind, AlertKind.gpuFanStopped);
      expect(alert.severity, AlertSeverity.critical);
      expect(alert.area, AlertArea.gpu);
    });

    test('a safe-speed group fires in 5 s and clears after recovery', () {
      final e = AlertEvaluator();
      _eval(
        e,
        _t0,
        groups: [_group(rpm: 1200, hasTurned: true, failsafe: false)],
      );
      var changes = _eval(
        e,
        _t0.add(const Duration(seconds: 1)),
        groups: [_group(rpm: 1200, hasTurned: true, failsafe: true)],
      );
      expect(changes.active, isEmpty);
      changes = _eval(
        e,
        _t0.add(const Duration(seconds: 6)),
        groups: [_group(rpm: 1200, hasTurned: true, failsafe: true)],
      );
      final alert = changes.fired.single;
      expect(alert.key.kind, AlertKind.fanFailsafe);
      expect(alert.severity, AlertSeverity.warning);

      final recovered = _t0.add(const Duration(seconds: 7));
      changes = _eval(
        e,
        recovered,
        groups: [_group(rpm: 1200, hasTurned: true, failsafe: false)],
      );
      expect(changes.resolved, isEmpty);
      changes = _eval(
        e,
        recovered.add(const Duration(seconds: 5)),
        groups: [_group(rpm: 1200, hasTurned: true, failsafe: false)],
      );
      expect(changes.resolved, hasLength(1));
    });
  });

  group('SSD SMART', () {
    test('caution, poor health, and a critical warning fire at once', () {
      final e = AlertEvaluator();
      final changes = _eval(
        e,
        _t0,
        ssds: [
          _ssd('nvme0', 'Drive A', health: SsdAlertHealth.caution),
          _ssd('nvme1', 'Drive B', health: SsdAlertHealth.bad),
          _ssd('nvme2', 'Drive C', hasCriticalWarning: true),
        ],
      );
      expect(changes.fired, hasLength(3));
      expect(
        changes.fired.singleWhere((a) => a.key.subject == 'nvme0').key.kind,
        AlertKind.ssdHealthCaution,
      );
      expect(
        changes.fired.singleWhere((a) => a.key.subject == 'nvme1').severity,
        AlertSeverity.critical,
      );
      expect(
        changes.fired.singleWhere((a) => a.key.subject == 'nvme2').key.kind,
        AlertKind.ssdCriticalWarning,
      );
    });

    test('a healthy drive clears its health alert in the same evaluation', () {
      final e = AlertEvaluator();
      _eval(
        e,
        _t0,
        ssds: [_ssd('nvme0', 'Drive', health: SsdAlertHealth.caution)],
      );
      final changes = _eval(
        e,
        _t0.add(const Duration(seconds: 1)),
        ssds: [_ssd('nvme0', 'Drive', health: SsdAlertHealth.good)],
      );
      expect(changes.resolved, hasLength(1));
      expect(changes.active, isEmpty);
    });

    test('missing SMART health is unknown and starts no alert', () {
      final e = AlertEvaluator();
      final changes = _eval(
        e,
        _t0,
        ssds: [_ssd('nvme0', 'Drive', health: null)],
      );
      expect(changes.fired, isEmpty);
      expect(changes.active, isEmpty);
    });
  });

  group('devices and stalled telemetry', () {
    test('a device lost after it connected fires warning and recovers', () {
      final e = AlertEvaluator();
      // Never seen connected: the Hardware screen already reports it.
      expect(
        _eval(e, _t0, devices: [_device(connected: false)]).active,
        isEmpty,
      );
      _eval(e, _t0, devices: [_device(connected: true)]);
      _eval(
        e,
        _t0.add(const Duration(seconds: 1)),
        devices: [_device(connected: false)],
      );
      final changes = _eval(
        e,
        _t0.add(const Duration(seconds: 6)),
        devices: [_device(connected: false)],
      );
      final alert = changes.fired.single;
      expect(alert.key.kind, AlertKind.deviceLost);
      expect(alert.severity, AlertSeverity.warning);
      expect(alert.area, AlertArea.gpu);
      expect(alert.subjectName, 'RX 9060 XT');
    });

    test('stale telemetry shows only the stalled alert and pauses others', () {
      final e = AlertEvaluator();
      final fired = _t0.add(const Duration(seconds: 30));
      _eval(e, _t0, cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 10)), cpu: 96);
      _eval(e, _t0.add(const Duration(seconds: 20)), cpu: 96);
      _eval(e, fired, cpu: 96);

      var changes = _eval(
        e,
        fired.add(const Duration(seconds: 1)),
        stale: true,
        cpu: 96,
      );
      final stalled = changes.fired.single;
      expect(stalled.key.kind, AlertKind.telemetryStalled);
      expect(stalled.area, AlertArea.hardware);
      final cpu = changes.active.singleWhere(
        (a) => a.key.kind == AlertKind.cpuTemperature,
      );
      expect(changes.active, contains(cpu));
      expect(changes.resolved, isEmpty);

      final fresh = fired.add(const Duration(seconds: 2));
      changes = _eval(e, fresh, stale: false, cpu: 96);
      expect(changes.fired, isEmpty, reason: 'the CPU alert stayed active');
      expect(changes.resolved, isEmpty);
      changes = _eval(
        e,
        fresh.add(const Duration(seconds: 5)),
        stale: false,
        cpu: 96,
      );
      expect(changes.resolved, hasLength(1));
      expect(changes.resolved.single.key.kind, AlertKind.telemetryStalled);
    });
  });

  test('active alerts list critical first, then oldest first', () {
    final e = AlertEvaluator();
    final start = _t0;
    // Start a warning first (fan group), then a critical (CPU) later.
    _eval(
      e,
      start,
      groups: [
        _group(group: 1, rpm: 0, hasTurned: true, commanded: true),
        _group(group: 2, rpm: 0, hasTurned: true, commanded: true),
      ],
      cpu: 96,
    );
    var changes = _eval(
      e,
      start.add(const Duration(seconds: 10)),
      groups: [
        _group(group: 1, rpm: 0, hasTurned: true, commanded: true),
        _group(group: 2, rpm: 0, hasTurned: true, commanded: true),
      ],
      cpu: 96,
    );
    expect(changes.fired.map((a) => a.key.kind), [
      AlertKind.fanStopped,
      AlertKind.fanStopped,
    ]);
    _eval(
      e,
      start.add(const Duration(seconds: 20)),
      groups: [
        _group(group: 1, rpm: 0, hasTurned: true, commanded: true),
        _group(group: 2, rpm: 0, hasTurned: true, commanded: true),
      ],
      cpu: 96,
    );
    changes = _eval(
      e,
      start.add(const Duration(seconds: 30)),
      groups: [
        _group(group: 1, rpm: 0, hasTurned: true, commanded: true),
        _group(group: 2, rpm: 0, hasTurned: true, commanded: true),
      ],
      cpu: 96,
    );
    expect(changes.active.map((a) => a.key.kind), [
      AlertKind.cpuTemperature,
      AlertKind.fanStopped,
      AlertKind.fanStopped,
    ]);
    // Same severity: the one that fired first comes first.
    expect(changes.active[1].key.subject, '1');
    expect(changes.active[2].key.subject, '2');
  });

  test('reset forgets active alerts and pending holds', () {
    final e = AlertEvaluator();
    _eval(e, _t0, cpu: 96);
    _eval(e, _t0.add(const Duration(seconds: 10)), cpu: 96);
    _eval(e, _t0.add(const Duration(seconds: 20)), cpu: 96);
    expect(
      _eval(e, _t0.add(const Duration(seconds: 30)), cpu: 96).fired,
      hasLength(1),
    );
    e.reset();
    final changes = _eval(e, _t0.add(const Duration(seconds: 31)), cpu: 96);
    expect(changes.fired, isEmpty, reason: 'the hold restarted after reset');
    expect(changes.active, isEmpty);
    expect(changes.nextDeadline, _t0.add(const Duration(seconds: 61)));
  });
}

SsdAlertInput _ssd(
  String controller,
  String name, {
  double? celsius,
  SsdAlertHealth? health,
  bool? hasCriticalWarning,
}) => SsdAlertInput(
  controller: controller,
  name: name,
  celsius: celsius,
  health: health,
  hasCriticalWarning: hasCriticalWarning,
);
