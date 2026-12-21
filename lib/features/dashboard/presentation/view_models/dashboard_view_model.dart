import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../alerts/alerts.dart' show alertsProvider;
import '../../../devices/devices.dart'
    show DeviceStatus, devicesProvider, lostDevicesProvider;
import '../../../fans/fans.dart'
    show fanGroupCount, fansProvider, fansStatusProvider;
import '../../../lighting/lighting.dart'
    show
        LightOutputState,
        InstalledEffect,
        InstalledEffectX,
        LightingConfigX,
        installedEffectsProvider,
        lightingProvider,
        lightingStatusProvider,
        nativeEffectById;
import '../../../monitoring/monitoring.dart'
    show
        Metrics,
        SensorHistory,
        SsdInfo,
        gpuFanState,
        monitoringProvider,
        sensorsStaleProvider;
import '../../../preferences/preferences.dart'
    show TemperatureUnit, preferencesProvider;
import 'dashboard_alerts_ui_state.dart';
import 'dashboard_cooling_group_ui_state.dart';
import 'dashboard_cooling_ui_state.dart';
import 'dashboard_cpu_ui_state.dart';
import 'dashboard_gpu_ui_state.dart';
import 'dashboard_lighting_ui_state.dart';
import 'dashboard_memory_ui_state.dart';
import 'dashboard_reading_ui_state.dart';
import 'dashboard_status_ui_state.dart';
import 'dashboard_storage_ui_state.dart';
import 'dashboard_ui_state.dart';

/// Motherboard CPU_FAN, where the AIO pump is connected.
final _pumpMetric = Metrics.boardFans.first.id;

/// The dashboard has no actions (opening a screen is the router's job), so
/// its ViewModel is an immutable value rebuilt when a source it reads changes;
/// each card compares its own part and rebuilds only when that part differs.
final dashboardViewModelProvider = Provider.autoDispose<DashboardUiState>((
  ref,
) {
  final monitoring = ref.watch(monitoringProvider);
  final history = monitoring.history;
  final sample = history.latest;
  final stale = ref.watch(sensorsStaleProvider);
  final unit = ref.watch(preferencesProvider.select((p) => p.temperatureUnit));
  final loading = sample == null;
  DashboardReadingUiState reading(String id) =>
      DashboardReadingUiState.of(sample, id);

  final devices = ref.watch(devicesProvider)?.devices;
  final lost = ref.watch(lostDevicesProvider);
  // A device that is missing and never was connected is not a detected one.
  final detected = [
    for (final d in devices ?? const [])
      if (d.status != DeviceStatus.missing || lost.contains(d.id)) d,
  ];
  final junction = reading(Metrics.gpuJunction);

  return DashboardUiState(
    status: DashboardStatusUiState(
      hasSample: !loading,
      stale: stale,
      devicesKnown: devices != null,
      deviceCount: detected.length,
      problemCount: detected.where((d) => d.status != DeviceStatus.ok).length,
    ),
    cpu: DashboardCpuUiState(
      loading: loading,
      stale: stale,
      unit: unit,
      temp: reading(Metrics.cpuTctl),
      tempSeries: history.series(Metrics.cpuTctl),
      usage: reading(Metrics.cpuUsage),
      clock: reading(Metrics.cpuClock),
    ),
    gpu: DashboardGpuUiState(
      loading: loading,
      stale: stale,
      unit: unit,
      junction: junction,
      junctionSeries: history.series(Metrics.gpuJunction),
      usage: reading(Metrics.gpuUsage),
      power: reading(Metrics.gpuPower),
      vramUsed: reading(Metrics.gpuVramUsed),
      vramTotal: reading(Metrics.gpuVramTotal),
    ),
    memory: DashboardMemoryUiState(
      loading: loading,
      stale: stale,
      unit: unit,
      used: reading(Metrics.memUsed),
      total: reading(Metrics.memTotal),
      dimmTemps: [
        for (var slot = 1; slot <= 2; slot++)
          if (history.seen(Metrics.dimmTemp(slot)))
            reading(Metrics.dimmTemp(slot)),
      ],
    ),
    cooling: _cooling(ref, history, stale, unit, reading, junction),
    lighting: _lighting(ref),
    storage: _storage(monitoring.ssds, history, stale, unit),
    alerts: DashboardAlertsUiState(
      enabled: ref.watch(alertsProvider.select((s) => s.config.enabled)),
      alerts: ref.watch(alertsProvider.select((s) => s.active)),
    ),
  );
});

DashboardCoolingUiState _cooling(
  Ref ref,
  SensorHistory history,
  bool stale,
  TemperatureUnit unit,
  DashboardReadingUiState Function(String id) reading,
  DashboardReadingUiState junction,
) {
  final config = ref.watch(fansProvider);
  final status = ref.watch(fansStatusProvider);
  final gpuFan = reading(Metrics.gpuFan);
  return DashboardCoolingUiState(
    stale: stale,
    unit: unit,
    groups: [
      for (var g = 0; g < fanGroupCount; g++)
        // Port 0 is usually empty: show it only when it has turned.
        if (g > 0 && history.seen(Metrics.alv2Rpm(g)) ||
            history.everPositive(Metrics.alv2Rpm(g)))
          DashboardCoolingGroupUiState(
            group: g,
            name: config[g].name,
            rpm: reading(Metrics.alv2Rpm(g)),
            duty: status?.groups.where((s) => s.group == g).firstOrNull?.duty,
            failsafe:
                status?.groups
                    .where((s) => s.group == g)
                    .firstOrNull
                    ?.failsafe ??
                false,
          ),
    ],
    hubOk: status?.hubOk,
    pump: reading(_pumpMetric),
    gpuFan: gpuFan,
    gpuFanState: gpuFanState(rpm: gpuFan.value, junction: junction.value),
  );
}

DashboardLightingUiState _lighting(Ref ref) {
  final config = ref.watch(lightingProvider);
  final status = ref.watch(lightingStatusProvider);
  final installed = ref.watch(installedEffectsProvider).value ?? const [];
  // The lighting screen lists every device except hub ports without fans.
  final outputs = [
    if (status != null)
      for (final entry in status.devices.entries)
        if (!entry.key.isFan || config.hasFans(entry.key)) entry.value,
  ];
  return DashboardLightingUiState(
    argbOff: config.argbOff,
    effectId: config.effectId,
    effectTitle: _effectTitle(config.effectId, installed),
    brightnessPercent: (config.brightness * 100).round(),
    hasStatus: status != null,
    total: outputs.length,
    available: outputs.where((o) => o.state == LightOutputState.ok).length,
    unavailable: outputs
        .where((o) => o.state == LightOutputState.unavailable)
        .length,
  );
}

DashboardStorageUiState _storage(
  List<SsdInfo>? ssds,
  SensorHistory history,
  bool stale,
  TemperatureUnit unit,
) {
  final drives = ssds ?? const <SsdInfo>[];
  final temps = [
    for (final ssd in drives)
      ?(history.latest?[Metrics.ssdTemp(ssd.controller)] ??
          ssd.smart?.compositeCelsius),
  ];
  return DashboardStorageUiState(
    loading: ssds == null,
    stale: stale,
    unit: unit,
    driveCount: drives.length,
    hottestCelsius: temps.isEmpty
        ? null
        : temps.reduce((a, b) => a > b ? a : b),
    worstHealth: DashboardStorageUiState.worstOf([
      for (final ssd in drives) ?ssd.smart?.health,
    ]),
  );
}

/// Name of the effect [id] when the catalog has no label for it: a native
/// effect's name, an installed effect's title, else the id itself.
String _effectTitle(String id, List<InstalledEffect> installed) =>
    nativeEffectById(id)?.name ??
    installed.where((e) => e.effectId == id).firstOrNull?.title ??
    id;
