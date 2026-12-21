import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumivent/core/engine/simulated_engine.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/system/system.dart';

import '../../fake_engine.dart';
import '../dashboard/dashboard_fixtures.dart';
import 'fixed_diagnostics.dart';

/// One environment check of the udev rules, installed.
const environmentChecks = [
  DiagnosticCheck(
    DiagnosticId.udevRules,
    CheckState.ok,
    UdevRulesData(installed: true),
  ),
  DiagnosticCheck(DiagnosticId.boardSensors, CheckState.warn),
];

/// Devices with a missing permission and a competing program.
final diagnosticsSnapshot = DeviceSnapshot(
  devices: const [
    DeviceInfo(
      id: 'alv2',
      kind: DeviceKind.fans,
      label: DeviceLabel.alv2Fans,
      model: 'Lian Li UNI FAN AL V2',
      status: DeviceStatus.ok,
      detail: 'firmware v0.4',
    ),
    DeviceInfo(
      id: 'fury-1',
      kind: DeviceKind.memory,
      label: DeviceLabel.memoryModule,
      slot: 1,
      model: 'Kingston Fury DDR5',
      status: DeviceStatus.noPermission,
      issue: DeviceIssue.udevRules,
    ),
  ],
  conflicts: const ['OpenRGB'],
  scannedAt: DateTime(2026, 10, 18),
);

/// A container for the diagnostics page: fake engine, fixed environment
/// checks, and the chosen backend mode.
ProviderContainer diagnosticsContainer(
  FakeEngine engine, {
  bool simulated = false,
}) => dashboardContainer(
  engine,
  overrides: [
    simulatedEngineProvider.overrideWithValue(simulated),
    environmentDiagnosticsProvider.overrideWithValue(
      const FixedDiagnostics(environmentChecks),
    ),
  ],
);
