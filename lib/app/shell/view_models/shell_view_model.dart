import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/engine/engine_state.dart';
import '../../../core/engine/engine_state_notifier.dart';
import '../../../features/alerts/alerts.dart' show alertsProvider;
import '../../../features/devices/devices.dart';
import '../../../features/lighting/lighting.dart';
import '../../../features/monitoring/monitoring.dart';
import '../../../features/preferences/preferences.dart';
import '../../backend/backend_mode.dart';
import '../../navigation/app_route.dart';
import '../../navigation/router.dart';
import 'shell_ui_state.dart';

/// Presentation state of the shell frame (sidebar and top bar): readings and
/// the global ARGB switch. The current page belongs to the router.
class ShellViewModel extends Notifier<ShellUiState> {
  @override
  ShellUiState build() => ShellUiState(
    temperatureUnit: ref.watch(
      preferencesProvider.select((p) => p.temperatureUnit),
    ),
    argbOff: ref.watch(lightingProvider.select((c) => c.argbOff)),
    simulated: ref.watch(backendModeProvider) == BackendMode.fake,
    latestSensors: ref.watch(monitoringProvider.select((m) => m.latest)),
    sensorsStale: ref.watch(sensorsStaleProvider),
    devices: ref.watch(devicesProvider),
    lostDevices: ref.watch(lostDevicesProvider),
    activeAlerts: ref.watch(alertsProvider.select((s) => s.active.length)),
    engineLost: ref.watch(engineStateProvider) == EngineState.lost,
  );

  /// Opens a destination through the router, so the address and the page agree.
  void go(AppRoute route) => ref.read(routerProvider).go(route.path);

  /// Turns all ARGB off (`true`) or back on (`false`).
  void setArgbOff(bool off) =>
      ref.read(lightingProvider.notifier).setArgbOff(off);
}

final shellViewModelProvider =
    NotifierProvider.autoDispose<ShellViewModel, ShellUiState>(
      ShellViewModel.new,
    );
