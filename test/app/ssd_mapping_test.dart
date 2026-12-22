import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/ssd_mapping.dart';
import 'package:lumivent/core/backend/nvme_fault.dart';
import 'package:lumivent/core/backend/nvme_health.dart';
import 'package:lumivent/core/backend/nvme_inventory.dart';
import 'package:lumivent/core/backend/nvme_smart_data.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  final at = DateTime.utc(2026, 12, 10, 12);

  test('fault kinds round-trip and match by name', () {
    for (final kind in SsdErrorKind.values) {
      expect(ssdErrorKindOf(nvmeFaultKindOf(kind)), kind);
    }
    for (final kind in NvmeFaultKind.values) {
      expect(nvmeFaultKindOf(ssdErrorKindOf(kind)), kind);
    }
    expect(
      SsdErrorKind.values.map((e) => e.name),
      NvmeFaultKind.values.map((e) => e.name),
    );
  });

  test('an inventory becomes an SsdsUpdated field by field', () {
    final event = ssdsUpdatedFrom(
      NvmeInventory(
        readAt: at,
        ssds: const [
          NvmeHealth(
            controller: 'nvme0',
            model: 'M',
            serial: 'S',
            firmware: 'F',
            capacityBytes: 2000,
            smart: NvmeSmartData(
              criticalWarning: 1,
              compositeKelvin: 310,
              availableSpare: 99,
              availableSpareThreshold: 10,
              percentageUsed: 5,
              dataUnitsRead: 11,
              dataUnitsWritten: 12,
              hostReadCommands: 13,
              hostWriteCommands: 14,
              controllerBusyMinutes: 15,
              powerCycles: 16,
              powerOnHours: 17,
              unsafeShutdowns: 18,
              mediaErrors: 19,
              errorLogEntries: 20,
              warningTempMinutes: 21,
              criticalTempMinutes: 22,
              sensorsKelvin: [310, 0],
            ),
          ),
          NvmeHealth(
            controller: 'nvme1',
            model: 'M2',
            serial: 'S2',
            firmware: 'F2',
            fault: NvmeFault(
              NvmeFaultKind.helperExit,
              message: 'm',
              exitCode: 4,
              stderr: 'e',
            ),
          ),
        ],
      ),
    );
    expect(event.readAt, at);
    final first = event.ssds[0];
    expect(first.controller, 'nvme0');
    expect(first.model, 'M');
    expect(first.serial, 'S');
    expect(first.firmware, 'F');
    expect(first.capacityBytes, 2000);
    expect(first.smartError, isNull);
    final smart = first.smart!;
    expect(smart.criticalWarning, 1);
    expect(smart.compositeKelvin, 310);
    expect(smart.availableSpare, 99);
    expect(smart.availableSpareThreshold, 10);
    expect(smart.percentageUsed, 5);
    expect(smart.dataUnitsRead, 11);
    expect(smart.dataUnitsWritten, 12);
    expect(smart.hostReadCommands, 13);
    expect(smart.hostWriteCommands, 14);
    expect(smart.controllerBusyMinutes, 15);
    expect(smart.powerCycles, 16);
    expect(smart.powerOnHours, 17);
    expect(smart.unsafeShutdowns, 18);
    expect(smart.mediaErrors, 19);
    expect(smart.errorLogEntries, 20);
    expect(smart.warningTempMinutes, 21);
    expect(smart.criticalTempMinutes, 22);
    expect(smart.sensorsKelvin, [310, 0]);
    final second = event.ssds[1];
    expect(second.smart, isNull);
    expect(second.capacityBytes, isNull);
    expect(second.smartError!.kind, SsdErrorKind.helperExit);
    expect(second.smartError!.message, 'm');
    expect(second.smartError!.exitCode, 4);
    expect(second.smartError!.stderr, 'e');
  });

  test('an SsdsUpdated survives the trip through the transport model', () {
    final original = SsdsUpdated([
      SsdInfo(
        controller: 'nvme0',
        model: 'M',
        serial: 'S',
        firmware: 'F',
        smartError: const SsdSmartError(SsdErrorKind.device, message: 'x'),
      ),
    ], at);
    final back = ssdsUpdatedFrom(nvmeInventoryOf(original));
    expect(back.readAt, at);
    expect(back.ssds.single.controller, 'nvme0');
    expect(back.ssds.single.smart, isNull);
    expect(back.ssds.single.smartError!.kind, SsdErrorKind.device);
    expect(back.ssds.single.smartError!.message, 'x');
  });

  test('a SMART log survives the trip through the transport model', () {
    const log = NvmeSmartLog(
      criticalWarning: 1,
      compositeKelvin: 310,
      availableSpare: 99,
      availableSpareThreshold: 10,
      percentageUsed: 5,
      dataUnitsRead: 11,
      dataUnitsWritten: 12,
      hostReadCommands: 13,
      hostWriteCommands: 14,
      controllerBusyMinutes: 15,
      powerCycles: 16,
      powerOnHours: 17,
      unsafeShutdowns: 18,
      mediaErrors: 19,
      errorLogEntries: 20,
      warningTempMinutes: 21,
      criticalTempMinutes: 22,
      sensorsKelvin: [311, 0],
    );
    final inventory = nvmeInventoryOf(
      SsdsUpdated([
        SsdInfo(
          controller: 'nvme0',
          model: 'M',
          serial: 'S',
          firmware: 'F',
          capacityBytes: 2000,
          smart: log,
        ),
      ], at),
    );
    final transported = inventory.ssds.single;
    expect(transported.fault, isNull);
    expect(transported.capacityBytes, 2000);

    final back = ssdsUpdatedFrom(inventory).ssds.single.smart!;
    List<Object> fields(NvmeSmartLog s) => [
      s.criticalWarning,
      s.compositeKelvin,
      s.availableSpare,
      s.availableSpareThreshold,
      s.percentageUsed,
      s.dataUnitsRead,
      s.dataUnitsWritten,
      s.hostReadCommands,
      s.hostWriteCommands,
      s.controllerBusyMinutes,
      s.powerCycles,
      s.powerOnHours,
      s.unsafeShutdowns,
      s.mediaErrors,
      s.errorLogEntries,
      s.warningTempMinutes,
      s.criticalTempMinutes,
      s.sensorsKelvin,
    ];
    expect(fields(back), fields(log));
  });
}
