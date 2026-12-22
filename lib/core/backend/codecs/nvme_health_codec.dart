// JSON shape of the NVMe health. An SSD whose identity, SMART log, or fault is
// malformed is dropped: a half-read log is never shown as a healthy drive.

import '../nvme_fault.dart';
import '../nvme_health.dart';
import '../nvme_inventory.dart';
import '../nvme_smart_data.dart';
import 'json_fields.dart';

const _smartCounters = [
  'criticalWarning',
  'compositeKelvin',
  'availableSpare',
  'availableSpareThreshold',
  'percentageUsed',
  'dataUnitsRead',
  'dataUnitsWritten',
  'hostReadCommands',
  'hostWriteCommands',
  'controllerBusyMinutes',
  'powerCycles',
  'powerOnHours',
  'unsafeShutdowns',
  'mediaErrors',
  'errorLogEntries',
  'warningTempMinutes',
  'criticalTempMinutes',
];

Map<String, Object?> encodeNvmeSmartData(NvmeSmartData smart) => {
  'criticalWarning': smart.criticalWarning,
  'compositeKelvin': smart.compositeKelvin,
  'availableSpare': smart.availableSpare,
  'availableSpareThreshold': smart.availableSpareThreshold,
  'percentageUsed': smart.percentageUsed,
  'dataUnitsRead': smart.dataUnitsRead,
  'dataUnitsWritten': smart.dataUnitsWritten,
  'hostReadCommands': smart.hostReadCommands,
  'hostWriteCommands': smart.hostWriteCommands,
  'controllerBusyMinutes': smart.controllerBusyMinutes,
  'powerCycles': smart.powerCycles,
  'powerOnHours': smart.powerOnHours,
  'unsafeShutdowns': smart.unsafeShutdowns,
  'mediaErrors': smart.mediaErrors,
  'errorLogEntries': smart.errorLogEntries,
  'warningTempMinutes': smart.warningTempMinutes,
  'criticalTempMinutes': smart.criticalTempMinutes,
  'sensorsKelvin': smart.sensorsKelvin,
};

NvmeSmartData? decodeNvmeSmartData(Object? json) {
  final map = jsonMap(json);
  if (map == null) return null;
  final values = {for (final key in _smartCounters) key: jsonInt(map[key])};
  final sensors = map['sensorsKelvin'];
  if (values.values.any((v) => v == null) || sensors is! List) return null;
  final kelvin = [for (final s in sensors) jsonInt(s)];
  if (kelvin.any((k) => k == null)) return null;
  return NvmeSmartData(
    criticalWarning: values['criticalWarning']!,
    compositeKelvin: values['compositeKelvin']!,
    availableSpare: values['availableSpare']!,
    availableSpareThreshold: values['availableSpareThreshold']!,
    percentageUsed: values['percentageUsed']!,
    dataUnitsRead: values['dataUnitsRead']!,
    dataUnitsWritten: values['dataUnitsWritten']!,
    hostReadCommands: values['hostReadCommands']!,
    hostWriteCommands: values['hostWriteCommands']!,
    controllerBusyMinutes: values['controllerBusyMinutes']!,
    powerCycles: values['powerCycles']!,
    powerOnHours: values['powerOnHours']!,
    unsafeShutdowns: values['unsafeShutdowns']!,
    mediaErrors: values['mediaErrors']!,
    errorLogEntries: values['errorLogEntries']!,
    warningTempMinutes: values['warningTempMinutes']!,
    criticalTempMinutes: values['criticalTempMinutes']!,
    sensorsKelvin: [for (final k in kelvin) k!],
  );
}

Map<String, Object?> encodeNvmeFault(NvmeFault fault) => {
  'kind': fault.kind.name,
  'message': ?fault.message,
  'exitCode': ?fault.exitCode,
  'stderr': ?fault.stderr,
};

NvmeFault? decodeNvmeFault(Object? json) {
  final map = jsonMap(json);
  final kind = jsonEnum(NvmeFaultKind.values, map?['kind']);
  if (map == null || kind == null) return null;
  final message = map['message'];
  final stderr = map['stderr'];
  final exitCode = map['exitCode'];
  if (exitCode != null && exitCode is! int) return null;
  return NvmeFault(
    kind,
    message: message is String ? message : null,
    exitCode: exitCode as int?,
    stderr: stderr is String ? stderr : null,
  );
}

Map<String, Object?> encodeNvmeHealth(NvmeHealth health) => {
  'controller': health.controller,
  'model': health.model,
  'serial': health.serial,
  'firmware': health.firmware,
  'capacityBytes': ?health.capacityBytes,
  if (health.smart != null) 'smart': encodeNvmeSmartData(health.smart!),
  if (health.fault != null) 'fault': encodeNvmeFault(health.fault!),
};

NvmeHealth? decodeNvmeHealth(Object? json) {
  final map = jsonMap(json);
  final controller = map?['controller'];
  final model = map?['model'];
  final serial = map?['serial'];
  final firmware = map?['firmware'];
  if (map == null ||
      controller is! String ||
      controller.isEmpty ||
      model is! String ||
      serial is! String ||
      firmware is! String) {
    return null;
  }
  final capacity = jsonInt(map['capacityBytes']);
  final smart = decodeNvmeSmartData(map['smart']);
  final fault = decodeNvmeFault(map['fault']);
  if (jsonMalformed(map, 'capacityBytes', capacity) ||
      jsonMalformed(map, 'smart', smart) ||
      jsonMalformed(map, 'fault', fault)) {
    return null;
  }
  return NvmeHealth(
    controller: controller,
    model: model,
    serial: serial,
    firmware: firmware,
    capacityBytes: capacity,
    smart: smart,
    fault: fault,
  );
}

Map<String, Object?> encodeNvmeInventory(NvmeInventory inventory) => {
  'at': inventory.readAt.toUtc().toIso8601String(),
  'ssds': [for (final ssd in inventory.ssds) encodeNvmeHealth(ssd)],
};

NvmeInventory? decodeNvmeInventory(Object? json) {
  final map = jsonMap(json);
  final at = jsonDate(map?['at']);
  final ssds = map?['ssds'];
  if (map == null || at == null || ssds is! List) return null;
  return NvmeInventory(
    readAt: at,
    ssds: [for (final raw in ssds) ?decodeNvmeHealth(raw)],
  );
}
