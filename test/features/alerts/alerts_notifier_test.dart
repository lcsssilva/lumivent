import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/core/engine/simulated_engine.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/monitoring/application/sensors_stale_notifier.dart';
import 'package:lumivent/features/preferences/application/preferences_notifier.dart';
import 'package:lumivent/features/preferences/preferences.dart';

import '../../fake_engine.dart';
import '../../support/memory_alerts_repository.dart';
import '../../support/memory_preferences_repository.dart';
import '../../support/recording_desktop_notifier.dart';
import '../../support/throwing_desktop_notifier.dart';
import '../fans/memory_fans_repository.dart';
import '../monitoring/smart_fixture.dart';
import 'fake_alert_clock.dart';

void main() {
  late FakeEngine engine;
  late FakeAlertClock clock;
  late MemoryAlertsRepository repo;
  late MemoryPreferencesRepository prefs;
  late RecordingDesktopNotifier notifier;
  late ProviderContainer container;

  Future<void> settle() async {
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  void start({
    AlertsConfig config = const AlertsConfig(),
    bool simulated = false,
    DesktopNotifier? desktop,
    Preferences preferences = const Preferences(),
  }) {
    engine = FakeEngine();
    clock = FakeAlertClock();
    repo = MemoryAlertsRepository(config);
    prefs = MemoryPreferencesRepository()..preferences = preferences;
    notifier = RecordingDesktopNotifier();
    container = ProviderContainer(
      overrides: [
        engineProvider.overrideWithValue(engine),
        alertsRepositoryProvider.overrideWithValue(repo),
        desktopNotifierProvider.overrideWithValue(desktop ?? notifier),
        alertsClockProvider.overrideWithValue(clock.now),
        simulatedEngineProvider.overrideWithValue(simulated),
        sensorClockProvider.overrideWithValue(clock.now),
        sensorStaleAfterProvider.overrideWithValue(const Duration(seconds: 3)),
        preferencesRepositoryProvider.overrideWithValue(prefs),
        fansRepositoryProvider.overrideWithValue(MemoryFansRepository()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(alertsProvider, (_, _) {});
  }

  AlertsState alerts() => container.read(alertsProvider);

  Future<void> sample(
    double cpu, {
    Duration step = const Duration(seconds: 1),
  }) async {
    clock.advance(step);
    engine.emit(
      SensorsUpdated(SensorSample.checked(clock.t, {Metrics.cpuTctl: cpu})),
    );
    await settle();
  }

  SsdInfo ssd({int percentageUsed = 2}) => SsdInfo(
    controller: 'nvme0',
    model: 'Drive',
    serial: '1',
    firmware: '1',
    smart: smartLog(percentageUsed: percentageUsed),
  );

  Future<void> ssdHealth(int percentageUsed) async {
    clock.advance(const Duration(seconds: 1));
    engine.emit(SsdsUpdated([ssd(percentageUsed: percentageUsed)], clock.t));
    await settle();
  }

  test('a hot CPU fires after its hold, notifies once, and clears', () async {
    start();
    await sample(96);
    expect(alerts().active, isEmpty);
    expect(notifier.notifications, isEmpty);

    await sample(96, step: const Duration(seconds: 10));
    await sample(96, step: const Duration(seconds: 10));
    expect(alerts().active, isEmpty);

    final firedAt = clock.t.add(const Duration(seconds: 10));
    await sample(96, step: const Duration(seconds: 10));
    expect(alerts().active, hasLength(1));
    final alert = alerts().active.single;
    expect(alert.key.kind, AlertKind.cpuTemperature);
    expect(alert.value, 96);
    expect(alert.since, firedAt);
    expect(notifier.notifications, hasLength(1));
    final notification = notifier.notifications.single;
    expect(notification.title, 'CPU temperature high');
    expect(notification.body, 'The CPU is at 96 °C (limit 95 °C).');
    expect(notification.urgency, NotificationUrgency.critical);

    await sample(96);
    expect(notifier.notifications, hasLength(1), reason: 'fires once');

    // Recovery must hold for clearAfter (5 s) before the alert clears.
    await sample(75);
    expect(alerts().active, hasLength(1));
    await sample(75, step: const Duration(seconds: 4));
    expect(alerts().active, hasLength(1));
    await sample(75);
    expect(alerts().active, isEmpty);
    expect(alerts().history, hasLength(1));
    expect(alerts().history.single.alert.key.kind, AlertKind.cpuTemperature);
    expect(alerts().history.single.alert.since, firedAt);
    expect(alerts().history.single.resolvedAt, clock.t);
    expect(notifier.notifications, hasLength(1));
  });

  test('notifications off keeps the alert but sends nothing', () async {
    start(config: const AlertsConfig().copyWith(notifications: false));
    await ssdHealth(95);
    expect(alerts().active.single.key.kind, AlertKind.ssdHealthCaution);
    expect(notifier.notifications, isEmpty);
  });

  test('simulated notifications are marked and follow the unit', () async {
    start(
      simulated: true,
      preferences: const Preferences(
        temperatureUnit: TemperatureUnit.fahrenheit,
      ),
    );
    for (var i = 0; i < 4; i++) {
      await sample(96, step: const Duration(seconds: 10));
    }
    expect(alerts().active, hasLength(1));
    final n = notifier.notifications.single;
    expect(
      n.title,
      AppStrings.en.alerts.simulatedTitle('CPU temperature high'),
    );
    expect(n.body, 'The CPU is at 205 °F (limit 203 °F).');
  });

  test('a failing desktop notification does not stop evaluation', () async {
    final desktop = ThrowingDesktopNotifier();
    start(desktop: desktop);
    await ssdHealth(95);
    expect(desktop.calls, 1);
    expect(alerts().active, hasLength(1));
  });

  test(
    'the master switch off resolves active alerts with no notification',
    () async {
      start();
      await ssdHealth(95);
      expect(alerts().active, hasLength(1));
      expect(notifier.notifications, hasLength(1));

      container
          .read(alertsProvider.notifier)
          .change((c) => c.copyWith(enabled: false));
      expect(alerts().config.enabled, isFalse);
      expect(alerts().active, isEmpty);
      expect(alerts().history, hasLength(1));
      expect(
        alerts().history.single.alert.key.kind,
        AlertKind.ssdHealthCaution,
      );
      expect(alerts().history.single.resolvedAt, clock.t);
      expect(repo.saves, 1);

      // Nothing is evaluated while off.
      await ssdHealth(2);
      await ssdHealth(95);
      expect(alerts().active, isEmpty);
      expect(alerts().history, hasLength(1));
      expect(notifier.notifications, hasLength(1));

      // Turning it back on evaluates the current readings at once.
      container
          .read(alertsProvider.notifier)
          .change((c) => c.copyWith(enabled: true));
      expect(alerts().active, hasLength(1));
      expect(notifier.notifications, hasLength(2));
    },
  );

  test('history keeps the newest 100 cleared alerts', () async {
    start();
    for (var i = 0; i < 101; i++) {
      await ssdHealth(95);
      await ssdHealth(2);
    }
    expect(alerts().active, isEmpty);
    expect(alerts().history, hasLength(AlertsNotifier.historyCapacity));
    expect(alerts().history.first.resolvedAt, clock.t);
    expect(
      alerts().history.first.resolvedAt.isAfter(
        alerts().history.last.resolvedAt,
      ),
      isTrue,
      reason: 'newest first',
    );
  });

  test('change saves settings and a no-op change does not', () async {
    start();
    final before = alerts().config;
    container.read(alertsProvider.notifier).change((c) => c);
    expect(repo.saves, 0);
    expect(alerts().config, before);

    container
        .read(alertsProvider.notifier)
        .change((c) => c.withThreshold(AlertKind.cpuTemperature, celsius: 90));
    expect(repo.saves, 1);
    expect(repo.config.cpu.celsius, 90);
    expect(alerts().config.cpu.celsius, 90);
  });

  test('reload picks up settings imported from a file', () async {
    start();
    repo.config = const AlertsConfig(enabled: false, fanAlerts: false);
    container.read(alertsProvider.notifier).reload();
    expect(alerts().config.enabled, isFalse);
    expect(alerts().config.fanAlerts, isFalse);
    expect(repo.saves, 0);
  });

  test('stale telemetry fires the stalled alert and pauses the rest', () async {
    start();
    // The sample is older than sensorStaleAfter relative to the clock.
    engine.emit(
      SensorsUpdated(
        SensorSample.checked(clock.t.subtract(const Duration(minutes: 1)), {
          Metrics.cpuTctl: 96,
        }),
      ),
    );
    await settle();
    final kinds = alerts().active.map((a) => a.key.kind).toList();
    expect(kinds, contains(AlertKind.telemetryStalled));
    expect(kinds, isNot(contains(AlertKind.cpuTemperature)));
    expect(alerts().active.single.area, AlertArea.hardware);
  });
}
