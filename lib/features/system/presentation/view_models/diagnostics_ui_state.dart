import '../../../devices/devices.dart' show DeviceSnapshot;
import '../../domain/diagnostics/diagnostic_check.dart';

/// Whether readings have not arrived yet, are arriving, or stopped.
enum TelemetryState { waiting, live, stale }

/// Everything the diagnostics page shows.
class DiagnosticsUiState {
  const DiagnosticsUiState({
    required this.simulated,
    required this.stale,
    this.waiting = false,
    required this.environmentChecks,
    required this.engineChecks,
    this.devices,
    this.lostDevices = const {},
    this.checkingEnvironment = false,
  });

  /// Whether the simulated backend answers instead of the hardware.
  final bool simulated;

  /// Whether the telemetry stopped arriving.
  final bool stale;

  /// Whether no reading has arrived yet.
  final bool waiting;

  TelemetryState get telemetry => waiting
      ? TelemetryState.waiting
      : stale
      ? TelemetryState.stale
      : TelemetryState.live;

  /// Last device detection, `null` while the first scan runs.
  final DeviceSnapshot? devices;

  /// Ids of the devices that disappeared during this session.
  final Set<String> lostDevices;

  /// Permissions, drivers, and helpers of the operating system: the last
  /// finished run, empty when none has finished.
  final List<DiagnosticCheck> environmentChecks;

  /// Whether a run is in progress. With [environmentChecks] empty and no run,
  /// the checks failed.
  final bool checkingEnvironment;

  /// Checks of the running engine (hub synchronization, lighting loops).
  final List<DiagnosticCheck> engineChecks;
}
