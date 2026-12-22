import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/engine/simulated_engine.dart';
import '../../../devices/devices.dart'
    show devicesProvider, lostDevicesProvider;
import '../../../monitoring/monitoring.dart'
    show monitoringProvider, sensorsStaleProvider;
import '../../application/diagnostics_providers.dart';
import '../../application/runtime_checks.dart';
import 'diagnostics_ui_state.dart';

/// Presentation state and actions of the diagnostics page: backend mode,
/// telemetry freshness, devices, and the environment and engine checks.
class DiagnosticsViewModel extends Notifier<DiagnosticsUiState> {
  @override
  DiagnosticsUiState build() {
    final environment = ref.watch(diagnosticsProvider);
    return DiagnosticsUiState(
      simulated: ref.watch(simulatedEngineProvider),
      stale: ref.watch(sensorsStaleProvider),
      waiting: ref.watch(monitoringProvider.select((m) => m.latest == null)),
      devices: ref.watch(devicesProvider),
      lostDevices: ref.watch(lostDevicesProvider),
      environmentChecks: environment.value ?? const [],
      checkingEnvironment: environment.isLoading,
      engineChecks: ref.watch(runtimeChecksProvider),
    );
  }

  /// Asks the engine for a new device detection.
  void rescanDevices() => ref.read(devicesProvider.notifier).rescan();
}

final diagnosticsViewModelProvider =
    NotifierProvider.autoDispose<DiagnosticsViewModel, DiagnosticsUiState>(
      DiagnosticsViewModel.new,
    );
