import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/application/preferences_notifier.dart';

import '../../fake_engine.dart';
import '../../support/memory_alerts_repository.dart';
import '../../support/memory_lighting_repository.dart';
import '../../support/memory_preferences_repository.dart';
import '../../support/recording_desktop_notifier.dart';
import '../fans/memory_fans_repository.dart';

/// A container with the dashboard's sources backed by fakes and memory
/// repositories (nothing touches disk or hardware).
ProviderContainer dashboardContainer(
  FakeEngine engine, {
  MemoryFansRepository? fans,
  MemoryLightingRepository? lighting,
  List<Override> overrides = const [],
}) => ProviderContainer(
  overrides: [
    engineProvider.overrideWithValue(engine),
    fansRepositoryProvider.overrideWithValue(fans ?? MemoryFansRepository()),
    lightingRepositoryProvider.overrideWithValue(
      lighting ?? MemoryLightingRepository(),
    ),
    preferencesRepositoryProvider.overrideWithValue(
      MemoryPreferencesRepository(),
    ),
    alertsRepositoryProvider.overrideWithValue(MemoryAlertsRepository()),
    desktopNotifierProvider.overrideWithValue(RecordingDesktopNotifier()),
    ...overrides,
  ],
);

const gib = 1 << 30;

/// A fresh sample (so the sensors are not stale) with a typical reading.
SensorsUpdated sensorsUpdate(
  Map<String, double> values, {
  Iterable<String> invalid = const [],
  DateTime? at,
}) => SensorsUpdated(
  SensorSample.checked(at ?? DateTime.now(), values, alsoInvalid: invalid),
);

/// Readings of a healthy machine with the fan groups 1 and 2 turning.
const healthyReading = <String, double>{
  Metrics.cpuTctl: 52,
  Metrics.cpuUsage: 30,
  Metrics.cpuClock: 4200,
  Metrics.gpuJunction: 61,
  Metrics.gpuUsage: 12,
  Metrics.gpuPower: 80,
  Metrics.gpuFan: 1400,
  Metrics.gpuVramUsed: 2.5 * gib,
  Metrics.gpuVramTotal: 16.0 * gib,
  Metrics.memUsed: 8.0 * gib,
  Metrics.memTotal: 32.0 * gib,
  'board.fan.cpu': 2700,
  'alv2.g1': 1100,
  'alv2.g2': 1200,
};

DevicesChanged devicesUpdate(List<DeviceStatus> statuses) => DevicesChanged(
  DeviceSnapshot(
    devices: [
      for (final (i, status) in statuses.indexed)
        DeviceInfo(
          id: 'device-$i',
          kind: DeviceKind.fans,
          label: DeviceLabel.alv2Fans,
          model: 'Model $i',
          status: status,
        ),
    ],
    conflicts: const [],
    scannedAt: DateTime(2026),
  ),
);

LightingStatus lightingUpdate(Map<LightDeviceId, LightOutputState> states) =>
    LightingStatus({
      for (final MapEntry(:key, :value) in states.entries)
        key: LightOutputStatus(value),
    }, fps: 30);
