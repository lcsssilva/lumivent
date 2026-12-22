import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/alerts/presentation/view_models/alerts_ui_state.dart';
import 'package:lumivent/features/alerts/presentation/view_models/alerts_view_model.dart';
import 'package:lumivent/features/monitoring/application/sensors_stale_notifier.dart';
import 'package:lumivent/features/preferences/application/preferences_notifier.dart';
import 'package:lumivent/features/preferences/preferences.dart';

import '../../fake_engine.dart';
import '../../support/memory_alerts_repository.dart';
import '../../support/memory_preferences_repository.dart';
import '../../support/recording_desktop_notifier.dart';
import '../fans/memory_fans_repository.dart';
import 'fake_alert_clock.dart';

void main() {
  late ProviderContainer container;
  late MemoryAlertsRepository repo;
  late MemoryPreferencesRepository prefs;
  late FakeAlertClock clock;

  void start({
    AlertsConfig config = const AlertsConfig(),
    Preferences preferences = const Preferences(),
  }) {
    clock = FakeAlertClock();
    final engine = FakeEngine();
    repo = MemoryAlertsRepository(config);
    prefs = MemoryPreferencesRepository()..preferences = preferences;
    container = ProviderContainer(
      overrides: [
        engineProvider.overrideWithValue(engine),
        alertsRepositoryProvider.overrideWithValue(repo),
        desktopNotifierProvider.overrideWithValue(RecordingDesktopNotifier()),
        alertsClockProvider.overrideWithValue(clock.now),
        sensorClockProvider.overrideWithValue(clock.now),
        preferencesRepositoryProvider.overrideWithValue(prefs),
        fansRepositoryProvider.overrideWithValue(MemoryFansRepository()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(alertsViewModelProvider, (_, _) {});
  }

  AlertsViewModel viewModel() =>
      container.read(alertsViewModelProvider.notifier);
  AlertsUiState ui() => container.read(alertsViewModelProvider);

  test('builds from the alerts state and the temperature unit', () {
    start(
      preferences: const Preferences(
        temperatureUnit: TemperatureUnit.fahrenheit,
      ),
    );
    expect(ui().unit, TemperatureUnit.fahrenheit);
    expect(ui().config, const AlertsConfig());
    expect(ui().active, isEmpty);
    expect(ui().history, isEmpty);
  });

  test('switches apply the change and save it', () {
    start();
    viewModel()
      ..setEnabled(false)
      ..setNotifications(false)
      ..setFanAlerts(false)
      ..setDeviceAlerts(false)
      ..setSsdHealthAlerts(false);
    final config = ui().config;
    expect(config.enabled, isFalse);
    expect(config.notifications, isFalse);
    expect(config.fanAlerts, isFalse);
    expect(config.deviceAlerts, isFalse);
    expect(config.ssdHealthAlerts, isFalse);
    expect(repo.config, config);
    expect(repo.saves, 5);
    expect(ui().off, isTrue);
  });

  test('threshold switches and steps update and clamp the limit', () {
    start();
    viewModel()
      ..setThresholdEnabled(AlertKind.cpuTemperature, false)
      ..stepThreshold(AlertKind.cpuTemperature, 1);
    expect(ui().config.cpu.enabled, isFalse);
    expect(ui().config.cpu.celsius, 96);

    viewModel()
      ..setThresholdEnabled(AlertKind.cpuTemperature, true)
      ..stepThreshold(AlertKind.cpuTemperature, 100);
    expect(ui().config.cpu.enabled, isTrue);
    expect(ui().config.cpu.celsius, 110);

    viewModel().stepThreshold(AlertKind.cpuTemperature, -100);
    expect(ui().config.cpu.celsius, 60);

    viewModel().stepThreshold(AlertKind.gpuTemperature, -100);
    expect(ui().config.gpu.celsius, 70, reason: 'GPU minimum');
    viewModel().stepThreshold(AlertKind.ssdTemperature, 100);
    expect(ui().config.ssd.celsius, 90, reason: 'SSD maximum');
    expect(repo.config, ui().config);
  });

  test('thresholds step in whole degrees of the user unit', () {
    start(
      preferences: const Preferences(
        temperatureUnit: TemperatureUnit.fahrenheit,
      ),
    );
    // 95 °C shows as 203 °F; +1 °F = 204 °F = 95.56 °C.
    viewModel().stepThreshold(AlertKind.cpuTemperature, 1);
    expect(ui().config.cpu.celsius, closeTo((204 - 32) * 5 / 9, 1e-9));
    expect(repo.config.cpu.celsius, ui().config.cpu.celsius);

    // Step back down returns to the original 95 °C.
    viewModel().stepThreshold(AlertKind.cpuTemperature, -1);
    expect(ui().config.cpu.celsius, 95);
  });
}
