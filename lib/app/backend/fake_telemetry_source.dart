import 'dart:math' as math;

import '../../core/backend/device_descriptor.dart';
import '../../core/backend/device_inventory.dart';
import '../../core/backend/nvme_fault.dart';
import '../../core/backend/nvme_health.dart';
import '../../core/backend/nvme_inventory.dart';
import '../../core/backend/nvme_smart_data.dart';
import '../../core/backend/sensor_reading.dart';
import '../../features/devices/devices.dart';
import '../../features/monitoring/monitoring.dart';
import 'fake_scenario_profile.dart';
import 'reading_mapping.dart';

/// Deterministic hardware data for one [FakeScenarioProfile].
///
/// Energies and temperatures follow a slow sine so charts move without random
/// values (tests can assert exact readings). Readings the profile marks as
/// unavailable keep `value == null`; they are never reported as zero.
class FakeTelemetrySource {
  FakeTelemetrySource(this.profile);

  final FakeScenarioProfile profile;

  static const nvme = 'nvme0';

  /// Samples (ticks 0 to 4) a fan keeps turning before a scenario stops it.
  static const samplesBeforeStop = 5;

  List<SensorReading> readings(int tick, DateTime at) {
    final wave = math.sin(tick / 8);
    if (!profile.sensorsReadable) {
      return [
        for (final id in [
          Metrics.cpuTctl,
          Metrics.gpuJunction,
          Metrics.memUsed,
        ])
          SensorReading.unavailable(
            id: id,
            unit: _unitOf(id),
            readAt: at,
            source: 'simulated',
          ),
      ];
    }
    final cpu = profile.alertsFiring ? 99.0 : 52 + 6 * wave;
    return [
      SensorReading(
        id: Metrics.cpuTctl,
        unit: ReadingUnit.celsius,
        readAt: at,
        // The sensor answers an impossible value: reported as invalid, with the
        // raw number kept only as diagnostic data.
        value: profile.invalidCpuReading ? 255 : cpu,
        availability: profile.invalidCpuReading
            ? ReadingAvailability.invalid
            : ReadingAvailability.available,
        source: 'simulated/k10temp',
      ),
      SensorReading(
        id: Metrics.cpuTccd1,
        unit: ReadingUnit.celsius,
        readAt: at,
        value: cpu - 4,
        source: 'simulated/k10temp',
      ),
      SensorReading(
        id: Metrics.cpuClock,
        unit: ReadingUnit.megahertz,
        readAt: at,
        value: 4300 + 120 * wave,
        source: 'simulated/cpufreq',
      ),
      SensorReading(
        id: Metrics.cpuUsage,
        unit: ReadingUnit.percent,
        readAt: at,
        value: 18 + 12 * wave.abs(),
        source: 'simulated/proc-stat',
      ),
      ..._gpuReadings(wave, at),
      SensorReading(
        id: Metrics.memUsed,
        unit: ReadingUnit.bytes,
        readAt: at,
        value: 12 * _gib,
        source: 'simulated/meminfo',
      ),
      SensorReading(
        id: Metrics.memTotal,
        unit: ReadingUnit.bytes,
        readAt: at,
        value: 32 * _gib,
        source: 'simulated/meminfo',
      ),
      for (final slot in [1, 2])
        SensorReading(
          id: Metrics.dimmTemp(slot),
          unit: ReadingUnit.celsius,
          readAt: at,
          value: 58 - slot + wave,
          source: 'simulated/spd5118',
        ),
      for (final (i, def) in Metrics.boardTemps.indexed)
        SensorReading(
          id: def.id,
          unit: readingUnitOf(def.unit),
          readAt: at,
          value: 34 + i + 2 * wave,
          source: 'simulated/it8689e',
        ),
      ..._boardFans(tick, at),
      ..._hubFans(tick, at),
      SensorReading(
        id: Metrics.ssdTemp(nvme),
        unit: ReadingUnit.celsius,
        readAt: at,
        value: profile.alertsFiring ? 80.0 : 38 + wave,
        source: 'simulated/hwmon',
      ),
    ];
  }

  List<SensorReading> _gpuReadings(double wave, DateTime at) {
    if (!profile.gpuConnected) {
      return [
        for (final id in [
          Metrics.gpuJunction,
          Metrics.gpuEdge,
          Metrics.gpuMem,
          Metrics.gpuUsage,
          Metrics.gpuClock,
          Metrics.gpuFan,
          Metrics.gpuPower,
          Metrics.gpuVramUsed,
          Metrics.gpuVramTotal,
        ])
          SensorReading.unavailable(
            id: id,
            unit: _unitOf(id),
            readAt: at,
            source: 'simulated/amdgpu',
          ),
      ];
    }
    return [
      SensorReading(
        id: Metrics.gpuEdge,
        unit: ReadingUnit.celsius,
        readAt: at,
        value: 45 + 3 * wave,
        source: 'simulated/amdgpu',
      ),
      SensorReading(
        id: Metrics.gpuJunction,
        unit: ReadingUnit.celsius,
        readAt: at,
        value: profile.alertsFiring ? 108.0 : 58 + 5 * wave,
        source: 'simulated/amdgpu',
      ),
      SensorReading(
        id: Metrics.gpuMem,
        unit: ReadingUnit.celsius,
        readAt: at,
        value: 60 + 4 * wave,
        source: 'simulated/amdgpu',
      ),
      SensorReading(
        id: Metrics.gpuUsage,
        unit: ReadingUnit.percent,
        readAt: at,
        value: 32 + 18 * wave.abs(),
        source: 'simulated/amdgpu',
      ),
      SensorReading(
        id: Metrics.gpuClock,
        unit: ReadingUnit.megahertz,
        readAt: at,
        value: 2200.0 + 250 * wave,
        source: 'simulated/amdgpu',
      ),
      SensorReading(
        id: Metrics.gpuFan,
        unit: ReadingUnit.rpm,
        readAt: at,
        value: profile.fanStopped || profile.alertsFiring
            ? 0.0
            : 900 + 40 * wave,
        source: 'simulated/amdgpu',
      ),
      SensorReading(
        id: Metrics.gpuPower,
        unit: ReadingUnit.watts,
        readAt: at,
        value: 95 + 15 * wave,
        source: 'simulated/amdgpu',
      ),
      SensorReading(
        id: Metrics.gpuVramUsed,
        unit: ReadingUnit.bytes,
        readAt: at,
        value: 3.5 * _gib,
        source: 'simulated/amdgpu',
      ),
      SensorReading(
        id: Metrics.gpuVramTotal,
        unit: ReadingUnit.bytes,
        readAt: at,
        value: 8 * _gib,
        source: 'simulated/amdgpu',
      ),
    ];
  }

  List<SensorReading> _boardFans(int tick, DateTime at) => [
    for (final (i, def) in Metrics.boardFans.indexed)
      if (i == 0 && !profile.coolerConnected)
        SensorReading.unavailable(
          id: def.id,
          unit: ReadingUnit.rpm,
          readAt: at,
          source: 'simulated/it8689e',
        )
      else
        SensorReading(
          id: def.id,
          unit: ReadingUnit.rpm,
          readAt: at,
          value: i == 0 && profile.pumpStops && tick >= samplesBeforeStop
              ? 0.0
              : (i == 0 ? 2200 : 780 + i * 20).toDouble(),
          source: 'simulated/it8689e',
        ),
  ];

  List<SensorReading> _hubFans(int tick, DateTime at) {
    if (!profile.hubConnected) {
      return [
        for (var group = 0; group < 4; group++)
          SensorReading.unavailable(
            id: Metrics.alv2Rpm(group),
            unit: ReadingUnit.rpm,
            readAt: at,
            source: 'simulated/alv2',
          ),
      ];
    }
    return [
      // Group 0 is empty in the simulated hub; the UI hides it.
      for (var group = 1; group < 4; group++)
        SensorReading(
          id: Metrics.alv2Rpm(group),
          unit: ReadingUnit.rpm,
          readAt: at,
          value:
              profile.fanStopped ||
                  (profile.hubFanStops &&
                      group == 2 &&
                      tick >= samplesBeforeStop)
              ? 0.0
              : (1000 + group * 100 + tick % 10).toDouble(),
          source: 'simulated/alv2',
        ),
    ];
  }

  /// The simulated devices, with the capabilities of the real drivers.
  DeviceInventory devices(DateTime at) {
    final connected = profile.devicesConnected;
    DeviceDescriptor device({
      required String id,
      required HardwareDeviceKind kind,
      required String label,
      required String model,
      required bool present,
      required Set<HardwareCapability> capabilities,
    }) => DeviceDescriptor(
      id: id,
      kind: kind,
      label: label,
      model: model,
      status: connected && present
          ? HardwareConnectionStatus.connected
          : HardwareConnectionStatus.missing,
      capabilities: capabilities,
    );

    return DeviceInventory(
      devices: [
        device(
          id: 'simulated-alv2-hub',
          kind: HardwareDeviceKind.fanHub,
          label: DeviceLabel.alv2Fans.name,
          model: 'UNI FAN AL V2 hub (simulated)',
          present: profile.hubConnected,
          capabilities: const {
            HardwareCapability.fanSpeedRead,
            HardwareCapability.fanControl,
            HardwareCapability.lightingControl,
            HardwareCapability.firmwareEffects,
          },
        ),
        device(
          id: 'simulated-board',
          kind: HardwareDeviceKind.motherboard,
          label: DeviceLabel.boardAndCase.name,
          model: 'B650E AORUS MASTER (simulated)',
          present: connected,
          capabilities: const {
            HardwareCapability.lightingControl,
            HardwareCapability.firmwareEffects,
          },
        ),
        device(
          id: 'simulated-memory',
          kind: HardwareDeviceKind.memory,
          label: DeviceLabel.memoryModules.name,
          model: 'Kingston Fury DDR5 (simulated)',
          present: connected,
          capabilities: const {HardwareCapability.lightingControl},
        ),
        device(
          id: 'simulated-gpu',
          kind: HardwareDeviceKind.gpu,
          label: DeviceLabel.graphicsCard.name,
          model: 'RX 9060 XT (simulated)',
          present: profile.gpuConnected,
          capabilities: const {
            HardwareCapability.lightingControl,
            HardwareCapability.firmwareEffects,
          },
        ),
      ],
      scannedAt: at,
    );
  }

  NvmeInventory ssds(DateTime at) => NvmeInventory(
    readAt: at,
    ssds: [
      NvmeHealth(
        controller: nvme,
        model: 'Simulated NVMe 1TB',
        serial: 'SIM0000000001',
        firmware: '1.0',
        capacityBytes: 1000204886016,
        smart: profile.sensorsReadable
            ? NvmeSmartData(
                // Bit 0: available spare below the threshold.
                criticalWarning: profile.ssdFailing ? 1 : 0,
                compositeKelvin: 311,
                availableSpare: profile.ssdFailing ? 5 : 100,
                availableSpareThreshold: 10,
                // Remaining life 7 % (caution) or 0 % (bad); 96 % otherwise.
                percentageUsed: profile.ssdFailing
                    ? 100
                    : profile.ssdWearing
                    ? 93
                    : 4,
                dataUnitsRead: 123456,
                dataUnitsWritten: 98765,
                hostReadCommands: 1000000,
                hostWriteCommands: 500000,
                controllerBusyMinutes: 120,
                powerCycles: 300,
                powerOnHours: 4200,
                unsafeShutdowns: 20,
                mediaErrors: 0,
                errorLogEntries: 0,
                warningTempMinutes: 0,
                criticalTempMinutes: 0,
                sensorsKelvin: const [311, 0, 0, 0, 0, 0, 0, 0],
              )
            : null,
        fault: profile.sensorsReadable
            ? null
            : const NvmeFault(
                NvmeFaultKind.helperMissing,
                message: 'simulated: helper not installed',
              ),
      ),
    ],
  );

  static const _gib = 1073741824.0;

  static ReadingUnit _unitOf(String id) =>
      readingUnitOf(Metrics.unitOf(id) ?? MetricUnit.celsius);
}
