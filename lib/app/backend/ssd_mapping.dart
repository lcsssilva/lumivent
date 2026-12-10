import '../../core/backend/nvme_fault.dart';
import '../../core/backend/nvme_health.dart';
import '../../core/backend/nvme_inventory.dart';
import '../../core/backend/nvme_smart_data.dart';
import '../../features/monitoring/monitoring.dart';

// The only place where NVMe telemetry (`core/backend`) and the monitoring SSD
// events meet.

NvmeFaultKind nvmeFaultKindOf(SsdErrorKind kind) => switch (kind) {
  SsdErrorKind.helperMissing => NvmeFaultKind.helperMissing,
  SsdErrorKind.helperFailed => NvmeFaultKind.helperFailed,
  SsdErrorKind.helperExit => NvmeFaultKind.helperExit,
  SsdErrorKind.invalidResponse => NvmeFaultKind.invalidResponse,
  SsdErrorKind.device => NvmeFaultKind.device,
};

SsdErrorKind ssdErrorKindOf(NvmeFaultKind kind) => switch (kind) {
  NvmeFaultKind.helperMissing => SsdErrorKind.helperMissing,
  NvmeFaultKind.helperFailed => SsdErrorKind.helperFailed,
  NvmeFaultKind.helperExit => SsdErrorKind.helperExit,
  NvmeFaultKind.invalidResponse => SsdErrorKind.invalidResponse,
  NvmeFaultKind.device => SsdErrorKind.device,
};

/// The `SsdsUpdated` event for [inventory].
SsdsUpdated ssdsUpdatedFrom(NvmeInventory inventory) => SsdsUpdated([
  for (final ssd in inventory.ssds)
    SsdInfo(
      controller: ssd.controller,
      model: ssd.model,
      serial: ssd.serial,
      firmware: ssd.firmware,
      capacityBytes: ssd.capacityBytes,
      smart: ssd.smart == null ? null : _smartLogOf(ssd.smart!),
      smartError: ssd.fault == null
          ? null
          : SsdSmartError(
              ssdErrorKindOf(ssd.fault!.kind),
              message: ssd.fault!.message,
              exitCode: ssd.fault!.exitCode,
              stderr: ssd.fault!.stderr,
            ),
    ),
], inventory.readAt);

/// The transport inventory of an `SsdsUpdated` event.
NvmeInventory nvmeInventoryOf(SsdsUpdated event) => NvmeInventory(
  readAt: event.readAt,
  ssds: [
    for (final ssd in event.ssds)
      NvmeHealth(
        controller: ssd.controller,
        model: ssd.model,
        serial: ssd.serial,
        firmware: ssd.firmware,
        capacityBytes: ssd.capacityBytes,
        smart: ssd.smart == null ? null : _smartDataOf(ssd.smart!),
        fault: ssd.smartError == null
            ? null
            : NvmeFault(
                nvmeFaultKindOf(ssd.smartError!.kind),
                message: ssd.smartError!.message,
                exitCode: ssd.smartError!.exitCode,
                stderr: ssd.smartError!.stderr,
              ),
      ),
  ],
);

NvmeSmartLog _smartLogOf(NvmeSmartData s) => NvmeSmartLog(
  criticalWarning: s.criticalWarning,
  compositeKelvin: s.compositeKelvin,
  availableSpare: s.availableSpare,
  availableSpareThreshold: s.availableSpareThreshold,
  percentageUsed: s.percentageUsed,
  dataUnitsRead: s.dataUnitsRead,
  dataUnitsWritten: s.dataUnitsWritten,
  hostReadCommands: s.hostReadCommands,
  hostWriteCommands: s.hostWriteCommands,
  controllerBusyMinutes: s.controllerBusyMinutes,
  powerCycles: s.powerCycles,
  powerOnHours: s.powerOnHours,
  unsafeShutdowns: s.unsafeShutdowns,
  mediaErrors: s.mediaErrors,
  errorLogEntries: s.errorLogEntries,
  warningTempMinutes: s.warningTempMinutes,
  criticalTempMinutes: s.criticalTempMinutes,
  sensorsKelvin: s.sensorsKelvin,
);

NvmeSmartData _smartDataOf(NvmeSmartLog s) => NvmeSmartData(
  criticalWarning: s.criticalWarning,
  compositeKelvin: s.compositeKelvin,
  availableSpare: s.availableSpare,
  availableSpareThreshold: s.availableSpareThreshold,
  percentageUsed: s.percentageUsed,
  dataUnitsRead: s.dataUnitsRead,
  dataUnitsWritten: s.dataUnitsWritten,
  hostReadCommands: s.hostReadCommands,
  hostWriteCommands: s.hostWriteCommands,
  controllerBusyMinutes: s.controllerBusyMinutes,
  powerCycles: s.powerCycles,
  powerOnHours: s.powerOnHours,
  unsafeShutdowns: s.unsafeShutdowns,
  mediaErrors: s.mediaErrors,
  errorLogEntries: s.errorLogEntries,
  warningTempMinutes: s.warningTempMinutes,
  criticalTempMinutes: s.criticalTempMinutes,
  sensorsKelvin: s.sensorsKelvin,
);
