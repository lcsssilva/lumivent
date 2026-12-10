// JSON shape of the fan status. Unavailable values have no key; a group with a
// malformed field is dropped, never repaired.

import '../fan_group_telemetry.dart';
import '../fans_telemetry.dart';
import 'json_fields.dart';

Map<String, Object?> encodeFanGroupTelemetry(FanGroupTelemetry group) => {
  'group': group.group,
  'temperature': ?group.temperature,
  'rawTemperature': ?group.rawTemperature,
  'targetRpm': ?group.targetRpm,
  'duty': ?group.duty,
  'failsafe': group.failsafe,
};

FanGroupTelemetry? decodeFanGroupTelemetry(Object? json) {
  final map = jsonMap(json);
  if (map == null) return null;
  final group = jsonInt(map['group']);
  final temperature = jsonFinite(map['temperature']);
  final rawTemperature = jsonFinite(map['rawTemperature']);
  final targetRpm = jsonInt(map['targetRpm']);
  final duty = jsonInt(map['duty'], max: 100);
  final failsafe = map['failsafe'] ?? false;
  if (group == null ||
      failsafe is! bool ||
      jsonMalformed(map, 'temperature', temperature) ||
      jsonMalformed(map, 'rawTemperature', rawTemperature) ||
      jsonMalformed(map, 'targetRpm', targetRpm) ||
      jsonMalformed(map, 'duty', duty)) {
    return null;
  }
  return FanGroupTelemetry(
    group: group,
    temperature: temperature,
    rawTemperature: rawTemperature,
    targetRpm: targetRpm,
    duty: duty,
    failsafe: failsafe,
  );
}

Map<String, Object?> encodeFansTelemetry(FansTelemetry fans) => {
  'hubOk': fans.hubOk,
  'syncOff': fans.syncOff,
  'groups': [for (final group in fans.groups) encodeFanGroupTelemetry(group)],
};

FansTelemetry? decodeFansTelemetry(Object? json) {
  final map = jsonMap(json);
  final hubOk = map?['hubOk'];
  final syncOff = map?['syncOff'] ?? false;
  final groups = map?['groups'];
  if (map == null || hubOk is! bool || syncOff is! bool || groups is! List) {
    return null;
  }
  return FansTelemetry(
    hubOk: hubOk,
    syncOff: syncOff,
    groups: [for (final raw in groups) ?decodeFanGroupTelemetry(raw)],
  );
}
