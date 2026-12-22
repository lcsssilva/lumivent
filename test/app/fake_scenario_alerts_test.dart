import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/devices_mapping.dart';
import 'package:lumivent/app/backend/fake_backend.dart';
import 'package:lumivent/app/backend/fake_scenario.dart';
import 'package:lumivent/app/backend/fake_scenario_profile.dart';
import 'package:lumivent/app/backend/fake_telemetry_source.dart';
import 'package:lumivent/app/backend/reading_mapping.dart';
import 'package:lumivent/app/backend/ssd_mapping.dart';
import 'package:lumivent/core/backend/telemetry_snapshot.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/monitoring/application/sensors_stale_notifier.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/application/preferences_notifier.dart';

import '../fake_engine.dart';
import '../features/alerts/fake_alert_clock.dart';
import '../features/fans/memory_fans_repository.dart';
import '../support/memory_alerts_repository.dart';
import '../support/memory_preferences_repository.dart';
import '../support/recording_desktop_notifier.dart';

/// Feeds a simulated scenario, second by second, through the real alert
/// rules and checks which alerts end up active.
void main() {
  Future<Set<AlertKind>> firedBy(
    FakeScenario scenario, {
    int seconds = 60,
    int? loseGpuAtSecond,
  }) async {
    final engine = FakeEngine();
    final clock = FakeAlertClock();
    final container = ProviderContainer(
      overrides: [
        engineProvider.overrideWithValue(engine),
        alertsRepositoryProvider.overrideWithValue(MemoryAlertsRepository()),
        desktopNotifierProvider.overrideWithValue(RecordingDesktopNotifier()),
        alertsClockProvider.overrideWithValue(clock.now),
        sensorClockProvider.overrideWithValue(clock.now),
        preferencesRepositoryProvider.overrideWithValue(
          MemoryPreferencesRepository(),
        ),
        fansRepositoryProvider.overrideWithValue(MemoryFansRepository()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(alertsProvider, (_, _) {});

    // Only used for the statuses the backend builds itself.
    final backend = FakeBackend(scenario, period: const Duration(hours: 1));
    addTearDown(backend.shutdown);
    final profile = FakeScenarioProfile.of(scenario);
    final source = FakeTelemetrySource(profile);
    final lostSource = FakeTelemetrySource(profile.withoutGpu);

    for (var tick = 0; tick < seconds; tick++) {
      final lost = loseGpuAtSecond != null && tick >= loseGpuAtSecond;
      final current = lost ? lostSource : source;
      engine
        ..emit(devicesChangedFrom(current.devices(clock.t)))
        ..emit(ssdsUpdatedFrom(current.ssds(clock.t)))
        ..emit(backend.lastEvent<FansStatus>()!)
        ..emit(
          SensorsUpdated(
            sensorSampleFrom(
              TelemetrySnapshot(
                sequence: tick,
                capturedAt: clock.t,
                readings: current.readings(tick, clock.t),
              ),
            ),
          ),
        );
      await Future<void>.delayed(Duration.zero);
      clock.advance(const Duration(seconds: 1));
    }
    return {for (final a in container.read(alertsProvider).active) a.key.kind};
  }

  test('the pump scenario fires the pump alert', () async {
    expect(await firedBy(FakeScenario.pumpStopped), {AlertKind.pumpStopped});
  });

  test('the hub fan scenario fires the stopped fan alert', () async {
    expect(await firedBy(FakeScenario.hubFanStopped), {AlertKind.fanStopped});
  });

  test('the failsafe scenario fires the failsafe alert', () async {
    expect(await firedBy(FakeScenario.fanFailsafe), {AlertKind.fanFailsafe});
  });

  test('the wearing SSD scenario fires the caution alert', () async {
    expect(await firedBy(FakeScenario.ssdWearing), {
      AlertKind.ssdHealthCaution,
    });
  });

  test('the failing SSD scenario fires the bad health and warning', () async {
    expect(await firedBy(FakeScenario.ssdFailing), {
      AlertKind.ssdHealthBad,
      AlertKind.ssdCriticalWarning,
    });
  });

  test('the lost device scenario fires the device lost alert', () async {
    expect(await firedBy(FakeScenario.deviceLost, loseGpuAtSecond: 5), {
      AlertKind.deviceLost,
    });
  });
}
