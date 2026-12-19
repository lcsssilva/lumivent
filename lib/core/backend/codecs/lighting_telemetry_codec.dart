// JSON shape of the lighting status. A device or loop entry with a malformed
// field is dropped; an unknown enum is never mapped to a default.

import '../lighting_telemetry.dart';
import '../rgb_device_status.dart';
import '../rgb_loop_stats.dart';
import '../rgb_output_family.dart';
import 'json_fields.dart';

Map<String, Object?> encodeRgbDeviceStatus(RgbDeviceStatus status) => {
  'device': status.device,
  'state': status.state.name,
  'delivery': status.delivery.name,
  if (status.issue != null) 'issue': status.issue!.name,
  if (status.args.isNotEmpty) 'args': status.args,
};

RgbDeviceStatus? decodeRgbDeviceStatus(Object? json) {
  final map = jsonMap(json);
  final device = map?['device'];
  final state = jsonEnum(RgbOutputState.values, map?['state']);
  if (map == null || device is! String || device.isEmpty || state == null) {
    return null;
  }
  final issue = jsonEnum(RgbOutputIssue.values, map['issue']);
  if (jsonMalformed(map, 'issue', issue)) return null;
  // A missing delivery is "pending", never "sent"; an unknown one rejects the
  // device like an unknown issue does.
  final delivery = jsonEnum(RgbDelivery.values, map['delivery']);
  if (jsonMalformed(map, 'delivery', delivery)) return null;
  final rawArgs = map['args'];
  if (rawArgs != null &&
      (rawArgs is! List || rawArgs.any((a) => a is! String))) {
    return null;
  }
  return RgbDeviceStatus(
    device: device,
    state: state,
    issue: issue,
    delivery: delivery ?? RgbDelivery.pending,
    args: rawArgs == null ? const [] : List<String>.from(rawArgs as List),
  );
}

Map<String, Object?> encodeRgbLoopStats(RgbLoopStats stats) => {
  'family': stats.family.name,
  'fps': stats.fps,
  'sendMs': ?stats.sendMs,
};

RgbLoopStats? decodeRgbLoopStats(Object? json) {
  final map = jsonMap(json);
  final family = jsonEnum(RgbOutputFamily.values, map?['family']);
  final fps = jsonFinite(map?['fps']);
  if (map == null || family == null || fps == null || fps < 0) return null;
  final sendMs = jsonFinite(map['sendMs']);
  if (jsonMalformed(map, 'sendMs', sendMs) || (sendMs != null && sendMs < 0)) {
    return null;
  }
  return RgbLoopStats(family: family, fps: fps, sendMs: sendMs);
}

Map<String, Object?> encodeLightingTelemetry(LightingTelemetry lighting) => {
  'fps': lighting.fps,
  'devices': [
    for (final device in lighting.devices) encodeRgbDeviceStatus(device),
  ],
  'loops': [for (final loop in lighting.loops) encodeRgbLoopStats(loop)],
};

LightingTelemetry? decodeLightingTelemetry(Object? json) {
  final map = jsonMap(json);
  final fps = jsonFinite(map?['fps']);
  final devices = map?['devices'];
  final loops = map?['loops'];
  if (map == null ||
      fps == null ||
      fps < 0 ||
      devices is! List ||
      (loops != null && loops is! List)) {
    return null;
  }
  return LightingTelemetry(
    fps: fps,
    devices: [for (final raw in devices) ?decodeRgbDeviceStatus(raw)],
    loops: [
      if (loops is List)
        for (final raw in loops) ?decodeRgbLoopStats(raw),
    ],
  );
}
