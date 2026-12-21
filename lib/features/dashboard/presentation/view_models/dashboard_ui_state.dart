import 'dashboard_alerts_ui_state.dart';
import 'dashboard_cooling_ui_state.dart';
import 'dashboard_cpu_ui_state.dart';
import 'dashboard_gpu_ui_state.dart';
import 'dashboard_lighting_ui_state.dart';
import 'dashboard_memory_ui_state.dart';
import 'dashboard_status_ui_state.dart';
import 'dashboard_storage_ui_state.dart';

/// Everything the dashboard shows, one immutable value per card. Each card
/// watches only its own value, so it rebuilds only when its own data changes.
class DashboardUiState {
  const DashboardUiState({
    required this.status,
    required this.cpu,
    required this.gpu,
    required this.memory,
    required this.cooling,
    required this.lighting,
    required this.storage,
    required this.alerts,
  });

  final DashboardStatusUiState status;
  final DashboardCpuUiState cpu;
  final DashboardGpuUiState gpu;
  final DashboardMemoryUiState memory;
  final DashboardCoolingUiState cooling;
  final DashboardLightingUiState lighting;
  final DashboardStorageUiState storage;
  final DashboardAlertsUiState alerts;

  @override
  bool operator ==(Object other) =>
      other is DashboardUiState &&
      other.status == status &&
      other.cpu == cpu &&
      other.gpu == gpu &&
      other.memory == memory &&
      other.cooling == cooling &&
      other.lighting == lighting &&
      other.storage == storage &&
      other.alerts == alerts;

  @override
  int get hashCode =>
      Object.hash(status, cpu, gpu, memory, cooling, lighting, storage, alerts);
}
