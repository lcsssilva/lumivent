// JSON shapes of the local backend contract.
//
// Used by the simulated backend today and by the future IPC transport. The
// decoders are tolerant with untrusted input: an invalid field is dropped
// instead of being guessed, and an available reading without a finite value
// is rejected rather than converted to zero.

import '../command_result.dart';
import '../device_descriptor.dart';
import '../sensor_reading.dart';
import '../telemetry_snapshot.dart';
import '../telemetry_trend.dart';
import '../telemetry_trend_bucket.dart';
import '../trend_metric_stats.dart';
import 'json_fields.dart';

Map<String, Object?> encodeSensorReading(SensorReading reading) => {
  'id': reading.id,
  'unit': reading.unit.name,
  'at': reading.readAt.toUtc().toIso8601String(),
  'availability': reading.availability.name,
  'value': ?reading.value,
  'source': ?reading.source,
};

SensorReading? decodeSensorReading(Object? json) {
  final map = jsonMap(json);
  final id = map?['id'];
  final unit = jsonEnum(ReadingUnit.values, map?['unit']);
  final at = jsonDate(map?['at']);
  final availability = jsonEnum(
    ReadingAvailability.values,
    map?['availability'],
  );
  if (map == null ||
      id is! String ||
      id.isEmpty ||
      unit == null ||
      at == null ||
      availability == null) {
    return null;
  }
  final rawValue = map['value'];
  final decoded = rawValue is num && rawValue.isFinite
      ? rawValue.toDouble()
      : null;
  if (availability == ReadingAvailability.available && decoded == null) {
    return null;
  }
  // A value with any other availability contradicts the contract: the reading
  // has no measurement, so the stray number is dropped instead of reported.
  final value = availability == ReadingAvailability.available ? decoded : null;
  final source = map['source'];
  return SensorReading(
    id: id,
    unit: unit,
    readAt: at,
    value: value,
    availability: availability,
    source: source is String ? source : null,
  );
}

Map<String, Object?> encodeDeviceDescriptor(DeviceDescriptor device) => {
  'id': device.id,
  'kind': device.kind.name,
  'model': device.model,
  'status': device.status.name,
  if (device.vendor != null) 'vendor': device.vendor,
  if (device.detail != null) 'detail': device.detail,
  'label': ?device.label,
  'slot': ?device.slot,
  'issue': ?device.issue,
  'issueArg': ?device.issueArg,
  'capabilities': [
    for (final capability in device.capabilities) capability.name,
  ],
};

DeviceDescriptor? decodeDeviceDescriptor(Object? json) {
  final map = jsonMap(json);
  final id = map?['id'];
  final kind = jsonEnum(HardwareDeviceKind.values, map?['kind']);
  final model = map?['model'];
  final status = jsonEnum(HardwareConnectionStatus.values, map?['status']);
  if (map == null ||
      id is! String ||
      id.isEmpty ||
      kind == null ||
      model is! String ||
      status == null) {
    return null;
  }
  final slot = jsonInt(map['slot'], min: 1);
  // A slot that is present but not a positive integer rejects the device: a
  // memory module on the wrong slot would be worse than a missing one.
  if (jsonMalformed(map, 'slot', slot)) return null;
  final vendor = map['vendor'];
  final detail = map['detail'];
  final label = map['label'];
  final issue = map['issue'];
  final issueArg = map['issueArg'];
  final rawCapabilities = map['capabilities'];
  return DeviceDescriptor(
    id: id,
    kind: kind,
    model: model,
    vendor: vendor is String ? vendor : null,
    status: status,
    detail: detail is String ? detail : null,
    label: label is String ? label : null,
    slot: slot,
    issue: issue is String ? issue : null,
    issueArg: issueArg is String ? issueArg : null,
    capabilities: {
      if (rawCapabilities is List)
        for (final name in rawCapabilities)
          ?jsonEnum(HardwareCapability.values, name),
    },
  );
}

Map<String, Object?> encodeCommandResult(CommandResult result) => {
  'command': result.command,
  'ok': result.isOk,
  if (result.error != null) 'error': result.error!.name,
  'message': ?result.message,
  'detail': ?result.detail,
};

CommandResult? decodeCommandResult(Object? json) {
  final map = jsonMap(json);
  final command = map?['command'];
  final ok = map?['ok'];
  if (map == null || command is! String || command.isEmpty || ok is! bool) {
    return null;
  }
  if (ok) {
    final detail = map['detail'];
    return CommandResult.ok(command, detail: detail is String ? detail : null);
  }
  final error = jsonEnum(CommandError.values, map['error']);
  if (error == null) return null;
  final message = map['message'];
  final detail = map['detail'];
  return CommandResult.failure(
    command,
    error,
    message: message is String ? message : null,
    detail: detail is String ? detail : null,
  );
}

Map<String, Object?> encodeTelemetrySnapshot(TelemetrySnapshot snapshot) => {
  'sequence': snapshot.sequence,
  'at': snapshot.capturedAt.toUtc().toIso8601String(),
  'readings': [
    for (final reading in snapshot.readings) encodeSensorReading(reading),
  ],
};

TelemetrySnapshot? decodeTelemetrySnapshot(Object? json) {
  final map = jsonMap(json);
  final sequence = map?['sequence'];
  final at = jsonDate(map?['at']);
  if (map == null || sequence is! int || at == null) return null;
  final rawReadings = map['readings'];
  return TelemetrySnapshot(
    sequence: sequence,
    capturedAt: at,
    readings: [
      if (rawReadings is List)
        for (final raw in rawReadings) ?decodeSensorReading(raw),
    ],
  );
}

Map<String, Object?> encodeTrendMetricStats(TrendMetricStats stats) => {
  'id': stats.id,
  'min': stats.min,
  'max': stats.max,
  'sum': stats.sum,
  'count': stats.count,
};

/// Statistics with a non-empty id, finite numbers, `min <= max`, at least one
/// reading, and an average inside `[min, max]`; anything else is dropped.
TrendMetricStats? decodeTrendMetricStats(Object? json) {
  final map = jsonMap(json);
  final id = map?['id'];
  final min = jsonFinite(map?['min']);
  final max = jsonFinite(map?['max']);
  final sum = jsonFinite(map?['sum']);
  final count = jsonInt(map?['count'], min: 1);
  if (id is! String ||
      id.isEmpty ||
      min == null ||
      max == null ||
      sum == null ||
      count == null ||
      min > max) {
    return null;
  }
  // Rounding in the sender may move the average a hair outside the range.
  final slack = 1e-9 * (1 + max.abs() + min.abs());
  final average = sum / count;
  if (average < min - slack || average > max + slack) return null;
  return TrendMetricStats(id: id, min: min, max: max, sum: sum, count: count);
}

Map<String, Object?> encodeTelemetryTrendBucket(TelemetryTrendBucket bucket) =>
    {
      'start': bucket.start.toUtc().toIso8601String(),
      'metrics': [
        for (final stats in bucket.metrics) encodeTrendMetricStats(stats),
      ],
    };

/// A bucket with a start time and at least one valid metric; invalid metrics
/// are dropped one by one.
TelemetryTrendBucket? decodeTelemetryTrendBucket(Object? json) {
  final map = jsonMap(json);
  final start = jsonDate(map?['start']);
  final raw = map?['metrics'];
  if (start == null || raw is! List) return null;
  final metrics = [for (final item in raw) ?decodeTrendMetricStats(item)];
  if (metrics.isEmpty) return null;
  return TelemetryTrendBucket(start: start, metrics: metrics);
}

Map<String, Object?> encodeTelemetryTrend(TelemetryTrend trend) => {
  'buckets': [
    for (final bucket in trend.buckets) encodeTelemetryTrendBucket(bucket),
  ],
};

TelemetryTrend? decodeTelemetryTrend(Object? json) {
  final map = jsonMap(json);
  final raw = map?['buckets'];
  if (raw is! List) return null;
  return TelemetryTrend(
    buckets: [for (final item in raw) ?decodeTelemetryTrendBucket(item)],
  );
}
