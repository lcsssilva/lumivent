import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/alerts/domain/alert_area.dart';
import 'package:lumivent/features/alerts/domain/alert_condition.dart';
import 'package:lumivent/features/alerts/domain/alert_inputs.dart';
import 'package:lumivent/features/alerts/domain/alert_key.dart';
import 'package:lumivent/features/alerts/domain/alert_kind.dart';
import 'package:lumivent/features/alerts/domain/alert_memory.dart';
import 'package:lumivent/features/alerts/domain/alert_observations.dart';
import 'package:lumivent/features/alerts/domain/alerts_config.dart';
import 'package:lumivent/features/alerts/domain/device_alert_input.dart';
import 'package:lumivent/features/alerts/domain/fan_group_alert_input.dart';
import 'package:lumivent/features/alerts/domain/ssd_alert_health.dart';
import 'package:lumivent/features/alerts/domain/ssd_alert_input.dart';

final _now = DateTime(2026, 1, 1, 12);

AlertInputs _inputs({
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
  now: _now,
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

const _cpuKey = AlertKey(AlertKind.cpuTemperature);
const _fanKey = AlertKey(AlertKind.fanStopped, '1');
const _pumpKey = AlertKey(AlertKind.pumpStopped);
const _deviceKey = AlertKey(AlertKind.deviceLost, 'gpu');

FanGroupAlertInput _group({double? rpm, bool? commanded, String? name}) =>
    FanGroupAlertInput(
      group: 1,
      name: name ?? 'Front',
      rpm: rpm,
      commanded: commanded,
    );

void main() {
  test('temperature condition uses the limit and the hysteresis band', () {
    var o = observeAlerts(
      _inputs(cpu: 95),
      const AlertsConfig(),
      AlertMemory(),
    )[_cpuKey]!;
    expect(o.condition, AlertCondition.violating);
    expect(o.area, AlertArea.cpu);
    expect(o.threshold, 95);
    expect(o.value, 95);

    o = observeAlerts(
      _inputs(cpu: 93),
      const AlertsConfig(),
      AlertMemory(),
    )[_cpuKey]!;
    expect(o.condition, AlertCondition.neutral, reason: 'within 3 °C band');

    o = observeAlerts(
      _inputs(cpu: 91),
      const AlertsConfig(),
      AlertMemory(),
    )[_cpuKey]!;
    expect(o.condition, AlertCondition.recovered);

    o = observeAlerts(
      _inputs(cpu: null),
      const AlertsConfig(),
      AlertMemory(),
    )[_cpuKey]!;
    expect(o.condition, AlertCondition.unknown);
  });

  test('a disabled threshold has no observation', () {
    final config = const AlertsConfig().withThreshold(
      AlertKind.cpuTemperature,
      enabled: false,
    );
    expect(
      observeAlerts(_inputs(cpu: 120), config, AlertMemory()),
      isNot(contains(_cpuKey)),
    );
  });

  test('while stale only the stalled alert is observed', () {
    final observations = observeAlerts(
      _inputs(stale: true, cpu: 99, gpu: 120),
      const AlertsConfig(),
      AlertMemory(),
    );
    expect(observations.keys, [const AlertKey(AlertKind.telemetryStalled)]);
    expect(observations.values.single.condition, AlertCondition.violating);
    expect(observations.values.single.area, AlertArea.hardware);

    final fresh = observeAlerts(
      _inputs(cpu: 52),
      const AlertsConfig(),
      AlertMemory(),
    )[const AlertKey(AlertKind.telemetryStalled)]!;
    expect(fresh.condition, AlertCondition.recovered);
  });

  test('SSD temperature, health, and critical warning are separate', () {
    final observations = observeAlerts(
      _inputs(
        ssds: const [
          SsdAlertInput(
            controller: 'nvme0',
            name: 'Drive',
            celsius: 80,
            health: SsdAlertHealth.caution,
            hasCriticalWarning: true,
          ),
        ],
      ),
      const AlertsConfig(),
      AlertMemory(),
    );
    final temp =
        observations[const AlertKey(AlertKind.ssdTemperature, 'nvme0')]!;
    expect(temp.condition, AlertCondition.violating);
    expect(temp.threshold, 75);
    expect(temp.area, AlertArea.storage);
    expect(
      observations[const AlertKey(AlertKind.ssdHealthCaution, 'nvme0')]!
          .condition,
      AlertCondition.violating,
    );
    expect(
      observations[const AlertKey(AlertKind.ssdHealthBad, 'nvme0')]!.condition,
      AlertCondition.recovered,
    );
    expect(
      observations[const AlertKey(AlertKind.ssdCriticalWarning, 'nvme0')]!
          .condition,
      AlertCondition.violating,
    );

    final unknown = observeAlerts(
      _inputs(
        ssds: const [SsdAlertInput(controller: 'nvme1', name: 'Other')],
      ),
      const AlertsConfig(),
      AlertMemory(),
    );
    expect(
      unknown[const AlertKey(AlertKind.ssdTemperature, 'nvme1')]!.condition,
      AlertCondition.unknown,
    );
    expect(
      unknown[const AlertKey(AlertKind.ssdHealthBad, 'nvme1')]!.condition,
      AlertCondition.unknown,
    );
    expect(
      unknown[const AlertKey(AlertKind.ssdCriticalWarning, 'nvme1')]!.condition,
      AlertCondition.unknown,
    );
  });

  test('fan group reports unknown, recovered, neutral, and violating', () {
    final memory = AlertMemory();
    var observations = observeAlerts(
      _inputs(groups: [_group(rpm: null, commanded: true)]),
      const AlertsConfig(),
      memory,
    );
    expect(
      observations[_fanKey]!.condition,
      AlertCondition.unknown,
      reason: 'no RPM reading',
    );

    observations = observeAlerts(
      _inputs(groups: [_group(rpm: 1200, commanded: true)]),
      const AlertsConfig(),
      memory,
    );
    expect(observations[_fanKey]!.condition, AlertCondition.recovered);
    expect(memory.fanGroupsTurned, contains(1));

    observations = observeAlerts(
      _inputs(groups: [_group(rpm: 0, commanded: false)]),
      const AlertsConfig(),
      memory,
    );
    expect(
      observations[_fanKey]!.condition,
      AlertCondition.recovered,
      reason: 'stopped deliberately',
    );

    observations = observeAlerts(
      _inputs(groups: [_group(rpm: 0, commanded: null)]),
      const AlertsConfig(),
      memory,
    );
    expect(observations[_fanKey]!.condition, AlertCondition.unknown);

    observations = observeAlerts(
      _inputs(groups: [_group(rpm: 0, commanded: true)]),
      const AlertsConfig(),
      memory,
    );
    expect(observations[_fanKey]!.condition, AlertCondition.violating);
    expect(observations[_fanKey]!.area, AlertArea.cooling);
    expect(observations[_fanKey]!.subjectName, 'Front');
  });

  test('an uncommanded group that never turned is neutral, not a fault', () {
    final observations = observeAlerts(
      _inputs(groups: [_group(rpm: 0, commanded: true)]),
      const AlertsConfig(),
      AlertMemory(),
    );
    expect(
      observations[_fanKey]!.condition,
      AlertCondition.neutral,
      reason: 'has not turned in this session',
    );
  });

  test('pump remembers that it turned', () {
    final memory = AlertMemory();
    var observations = observeAlerts(
      _inputs(pump: 0),
      const AlertsConfig(),
      memory,
    );
    expect(observations[_pumpKey]!.condition, AlertCondition.neutral);

    observations = observeAlerts(
      _inputs(pump: 2200),
      const AlertsConfig(),
      memory,
    );
    expect(observations[_pumpKey]!.condition, AlertCondition.recovered);
    expect(memory.pumpTurned, isTrue);

    observations = observeAlerts(
      _inputs(pump: 0),
      const AlertsConfig(),
      memory,
    );
    expect(observations[_pumpKey]!.condition, AlertCondition.violating);
    expect(observations[_pumpKey]!.area, AlertArea.cooling);
  });

  test('a device is only reported lost after it was connected', () {
    final memory = AlertMemory();
    const missing = DeviceAlertInput(
      id: 'gpu',
      name: 'RX 9060 XT',
      connected: false,
      area: AlertArea.gpu,
    );
    expect(
      observeAlerts(
        _inputs(devices: const [missing]),
        const AlertsConfig(),
        memory,
      ),
      isNot(contains(_deviceKey)),
    );

    observeAlerts(
      _inputs(
        devices: const [
          DeviceAlertInput(
            id: 'gpu',
            name: 'RX 9060 XT',
            connected: true,
            area: AlertArea.gpu,
          ),
        ],
      ),
      const AlertsConfig(),
      memory,
    );
    var observations = observeAlerts(
      _inputs(devices: const [missing]),
      const AlertsConfig(),
      memory,
    );
    expect(observations[_deviceKey]!.condition, AlertCondition.violating);
    expect(observations[_deviceKey]!.area, AlertArea.gpu);
    expect(observations[_deviceKey]!.subjectName, 'RX 9060 XT');

    observations = observeAlerts(
      _inputs(
        devices: const [
          DeviceAlertInput(
            id: 'gpu',
            name: 'RX 9060 XT',
            connected: true,
            area: AlertArea.gpu,
          ),
        ],
      ),
      const AlertsConfig(),
      memory,
    );
    expect(observations[_deviceKey]!.condition, AlertCondition.recovered);
  });

  test('grouped switches gate their alert kinds', () {
    const off = AlertsConfig(
      fanAlerts: false,
      deviceAlerts: false,
      ssdHealthAlerts: false,
    );
    final observations = observeAlerts(
      _inputs(
        pump: 0,
        pumpHasTurned: true,
        groups: [_group(rpm: 0, commanded: true)],
        gpuFanHot: true,
        ssds: const [
          SsdAlertInput(
            controller: 'nvme0',
            name: 'Drive',
            health: SsdAlertHealth.bad,
          ),
        ],
        devices: const [
          DeviceAlertInput(
            id: 'gpu',
            name: 'RX 9060 XT',
            connected: true,
            area: AlertArea.gpu,
          ),
        ],
      ),
      off,
      AlertMemory(),
    );
    expect(observations.keys.map((k) => k.kind).toSet(), {
      AlertKind.cpuTemperature,
      AlertKind.gpuTemperature,
      AlertKind.ssdTemperature,
    }, reason: 'fan, device, and telemetry kinds are off');
  });
}
