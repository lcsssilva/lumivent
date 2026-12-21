import '../../../devices/devices.dart' show DeviceSnapshot;
import '../../domain/diagnostics/diagnostic_check.dart';

/// Everything the diagnostics page shows.
class DiagnosticsUiState {
  const DiagnosticsUiState({
    required this.simulated,
    required this.stale,
    required this.environmentChecks,
    required this.engineChecks,
    this.devices,
  });

  /// Whether the simulated backend answers instead of the hardware.
  final bool simulated;

  /// Whether the telemetry stopped arriving.
  final bool stale;

  /// Last device detection, `null` while the first scan runs.
  final DeviceSnapshot? devices;

  /// Permissions, drivers, and helpers of the operating system.
  final List<DiagnosticCheck> environmentChecks;

  /// Checks of the running engine (hub synchronization, lighting loops).
  final List<DiagnosticCheck> engineChecks;
}
