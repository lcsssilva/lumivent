// Turns one set of inputs into the verdict on each condition (no timing).
//
// A missing or implausible reading is `unknown`: it neither starts an alert
// nor clears one as if the machine were fine.

import 'alert_area.dart';
import 'alert_condition.dart';
import 'alert_inputs.dart';
import 'alert_key.dart';
import 'alert_kind.dart';
import 'alert_memory.dart';
import 'alert_observation.dart';
import 'alert_threshold.dart';
import 'alerts_config.dart';
import 'fan_group_alert_input.dart';
import 'ssd_alert_health.dart';
import 'ssd_alert_input.dart';

/// The observations for [inputs] under [config], keyed by alert. A kind the
/// settings disable has no observation. While telemetry is stale only the
/// stalled alert is observed: readings are old, so nothing else is judged.
Map<AlertKey, AlertObservation> observeAlerts(
  AlertInputs inputs,
  AlertsConfig config,
  AlertMemory memory,
) {
  final out = <AlertKey, AlertObservation>{};
  void add(AlertObservation? o) {
    if (o != null && config.allows(o.key.kind)) out[o.key] = o;
  }

  const stalledKey = AlertKey(AlertKind.telemetryStalled);
  add(
    AlertObservation(
      key: stalledKey,
      condition: inputs.telemetryStale
          ? AlertCondition.violating
          : AlertCondition.recovered,
      area: AlertArea.hardware,
    ),
  );
  if (inputs.telemetryStale) return out;

  add(
    _temperature(
      AlertKind.cpuTemperature,
      null,
      null,
      AlertArea.cpu,
      inputs.cpuCelsius,
      config.cpu,
    ),
  );
  add(
    _temperature(
      AlertKind.gpuTemperature,
      null,
      null,
      AlertArea.gpu,
      inputs.gpuCelsius,
      config.gpu,
    ),
  );
  for (final ssd in inputs.ssds) {
    add(
      _temperature(
        AlertKind.ssdTemperature,
        ssd.controller,
        ssd.name,
        AlertArea.storage,
        ssd.celsius,
        config.ssd,
      ),
    );
    add(_ssdHealth(ssd, AlertKind.ssdHealthCaution, SsdAlertHealth.caution));
    add(_ssdHealth(ssd, AlertKind.ssdHealthBad, SsdAlertHealth.bad));
    final warn = ssd.hasCriticalWarning;
    add(
      AlertObservation(
        key: AlertKey(AlertKind.ssdCriticalWarning, ssd.controller),
        condition: warn == null
            ? AlertCondition.unknown
            : warn
            ? AlertCondition.violating
            : AlertCondition.recovered,
        area: AlertArea.storage,
        subjectName: ssd.name,
      ),
    );
  }

  add(_pump(inputs, memory));
  for (final group in inputs.fanGroups) {
    add(_fanStopped(group, memory));
    add(
      AlertObservation(
        key: AlertKey(AlertKind.fanFailsafe, '${group.group}'),
        condition: group.failsafe == null
            ? AlertCondition.unknown
            : group.failsafe!
            ? AlertCondition.violating
            : AlertCondition.recovered,
        area: AlertArea.cooling,
        subjectName: group.name.isEmpty ? null : group.name,
      ),
    );
  }
  final gpuFan = inputs.gpuFanStoppedHot;
  add(
    AlertObservation(
      key: const AlertKey(AlertKind.gpuFanStopped),
      condition: gpuFan == null
          ? AlertCondition.unknown
          : gpuFan
          ? AlertCondition.violating
          : AlertCondition.recovered,
      area: AlertArea.gpu,
    ),
  );

  if (inputs.fanHubAnswers == true) memory.fanHubAnswered = true;
  for (final device in inputs.devices) {
    // The scan can still find a hub that the fan loop can no longer command
    // (its worker died). Both are the same loss, so they share one alert.
    final isHub = device.area == AlertArea.fanHub;
    final silent =
        isHub && memory.fanHubAnswered && inputs.fanHubAnswers == false;
    final connected = device.connected && !silent;
    if (device.connected || (isHub && memory.fanHubAnswered)) {
      memory.devicesConnected.add(device.id);
    }
    // A device that never connected in this session is not an alert: the
    // Hardware screen already shows it.
    if (!memory.devicesConnected.contains(device.id)) continue;
    add(
      AlertObservation(
        key: AlertKey(AlertKind.deviceLost, device.id),
        condition: connected
            ? AlertCondition.recovered
            : AlertCondition.violating,
        area: device.area,
        subjectName: device.name,
      ),
    );
  }
  return out;
}

AlertObservation? _temperature(
  AlertKind kind,
  String? subject,
  String? name,
  AlertArea area,
  double? celsius,
  AlertThreshold threshold,
) {
  if (!threshold.enabled) return null;
  final limit = threshold.celsius;
  final condition = celsius == null
      ? AlertCondition.unknown
      : celsius >= limit
      ? AlertCondition.violating
      : celsius < limit - alertHysteresisCelsius
      ? AlertCondition.recovered
      : AlertCondition.neutral;
  return AlertObservation(
    key: AlertKey(kind, subject),
    condition: condition,
    area: area,
    value: celsius,
    threshold: limit,
    subjectName: name,
  );
}

AlertObservation _ssdHealth(
  SsdAlertInput ssd,
  AlertKind kind,
  SsdAlertHealth level,
) {
  final health = ssd.health;
  return AlertObservation(
    key: AlertKey(kind, ssd.controller),
    condition: health == null
        ? AlertCondition.unknown
        : health == level
        ? AlertCondition.violating
        : AlertCondition.recovered,
    area: AlertArea.storage,
    subjectName: ssd.name,
  );
}

AlertObservation _pump(AlertInputs inputs, AlertMemory memory) {
  final rpm = inputs.pumpRpm;
  if (rpm != null && rpm > 0) memory.pumpTurned = true;
  final turned = memory.pumpTurned || inputs.pumpHasTurned;
  return AlertObservation(
    key: const AlertKey(AlertKind.pumpStopped),
    condition: rpm == null
        ? AlertCondition.unknown
        : rpm > 0
        ? AlertCondition.recovered
        : turned
        ? AlertCondition.violating
        : AlertCondition.neutral,
    area: AlertArea.cooling,
    value: rpm,
  );
}

AlertObservation _fanStopped(FanGroupAlertInput group, AlertMemory memory) {
  final rpm = group.rpm;
  if (rpm != null && rpm > 0) memory.fanGroupsTurned.add(group.group);
  final turned =
      memory.fanGroupsTurned.contains(group.group) || group.hasTurned;
  final commanded = group.commanded;
  final AlertCondition condition;
  if (rpm == null) {
    condition = AlertCondition.unknown;
  } else if (rpm > 0) {
    condition = AlertCondition.recovered;
  } else if (commanded == null) {
    condition = AlertCondition.unknown;
  } else if (!commanded) {
    // Deliberately stopped (start/stop): nothing is wrong.
    condition = AlertCondition.recovered;
  } else {
    condition = turned ? AlertCondition.violating : AlertCondition.neutral;
  }
  return AlertObservation(
    key: AlertKey(AlertKind.fanStopped, '${group.group}'),
    condition: condition,
    area: AlertArea.cooling,
    value: rpm,
    subjectName: group.name.isEmpty ? null : group.name,
  );
}
