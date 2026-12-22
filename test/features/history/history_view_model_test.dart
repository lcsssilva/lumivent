import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/hardware/hardware.dart';
import 'package:lumivent/features/history/presentation/view_models/history_range.dart';
import 'package:lumivent/features/history/presentation/view_models/history_view_model.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/preferences.dart';

import '../../fake_engine.dart';
import '../dashboard/dashboard_fixtures.dart';
import 'history_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;

  setUp(() {
    engine = FakeEngine();
    container = historyContainer(engine);
    addTearDown(container.dispose);
    container.listen(historyViewModelProvider, (_, _) {});
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('waits for the trend, then shows it grouped by component', () async {
    expect(container.read(historyViewModelProvider).loading, isTrue);
    expect(engine.sent.whereType<RequestSensorTrend>(), hasLength(1));

    engine.emit(SensorTrendReplay(longTrend()));
    await settle();

    final ui = container.read(historyViewModelProvider);
    expect(ui.loading, isFalse);
    expect(ui.groups.map((g) => g.component), [
      HardwareComponentId.cpu,
      HardwareComponentId.gpu,
    ]);
  });

  test('the chosen range survives the rebuild of every new reading', () async {
    engine.emit(SensorTrendReplay(longTrend()));
    await settle();
    expect(
      container.read(historyViewModelProvider).range,
      HistoryRange.fiveMinutes,
    );

    container
        .read(historyViewModelProvider.notifier)
        .selectRange(HistoryRange.oneHour);
    expect(
      container.read(historyViewModelProvider).range,
      HistoryRange.oneHour,
    );

    engine.emit(SensorsUpdated(sampleAt(1200, {Metrics.cpuTctl: 70})));
    await settle();
    final ui = container.read(historyViewModelProvider);
    expect(ui.range, HistoryRange.oneHour, reason: 'build() ran again');
    expect(ui.groups.first.metrics.first.points, hasLength(121));
  });

  test('a longer range covers more of the trend', () async {
    engine.emit(SensorTrendReplay(longTrend()));
    await settle();
    final viewModel = container.read(historyViewModelProvider.notifier);
    int count() => container
        .read(historyViewModelProvider)
        .groups
        .first
        .metrics
        .first
        .stats
        .count;

    expect(count(), 30);
    viewModel.selectRange(HistoryRange.fifteenMinutes);
    expect(count(), 90);
    viewModel.selectRange(HistoryRange.oneHour);
    expect(count(), 120);
  });

  test('live samples fold into the trend and feed the Now column', () async {
    engine.emit(SensorTrendReplay(const SensorTrend()));
    await settle();
    expect(container.read(historyViewModelProvider).isEmpty, isTrue);

    engine.emit(sensorsUpdate(const {Metrics.cpuTctl: 61}));
    await settle();
    final ui = container.read(historyViewModelProvider);
    expect(ui.isEmpty, isFalse);
    final metric = ui.groups.single.metrics.single;
    expect(metric.current, 61);
    expect(metric.stats.max, 61);
  });

  test('follows the temperature unit preference', () async {
    engine.emit(SensorTrendReplay(longTrend()));
    await settle();
    expect(
      container.read(historyViewModelProvider).temperatureUnit,
      TemperatureUnit.celsius,
    );
    container
        .read(preferencesProvider.notifier)
        .change((p) => p.copyWith(temperatureUnit: TemperatureUnit.fahrenheit));
    await settle();
    expect(
      container.read(historyViewModelProvider).temperatureUnit,
      TemperatureUnit.fahrenheit,
    );
  });
}
