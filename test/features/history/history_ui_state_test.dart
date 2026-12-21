import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/hardware/hardware.dart';
import 'package:lumivent/features/history/presentation/view_models/history_range.dart';
import 'package:lumivent/features/history/presentation/view_models/history_ui_state.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/preferences.dart';

import 'history_fixtures.dart';

void main() {
  HistoryUiState state({
    SensorTrend? trend,
    HistoryRange range = HistoryRange.fiveMinutes,
    TemperatureUnit unit = TemperatureUnit.celsius,
    SensorSample? latest,
  }) => HistoryUiState(
    trend: trend,
    range: range,
    temperatureUnit: unit,
    latest: latest,
  );

  test('no trend is loading, an empty trend is empty', () {
    expect(state().loading, isTrue);
    expect(state().isEmpty, isFalse);
    expect(state().groups, isEmpty);

    final empty = state(trend: const SensorTrend());
    expect(empty.loading, isFalse);
    expect(empty.isEmpty, isTrue);
    expect(empty.groups, isEmpty);
  });

  test('metrics are grouped by component in the Hardware order', () {
    final ui = state(trend: longTrend(), range: HistoryRange.oneHour);
    expect(ui.groups.map((g) => g.component), [
      HardwareComponentId.cpu,
      HardwareComponentId.gpu,
    ]);
    expect(ui.groups.first.metrics.map((m) => m.id), [
      Metrics.cpuTctl,
      Metrics.cpuUsage,
    ]);
  });

  test('a metric never seen in the range is not listed', () {
    final long = longTrend();
    expect(
      state(
        trend: long,
        range: HistoryRange.oneHour,
      ).groups.map((g) => g.component),
      contains(HardwareComponentId.gpu),
    );
    final recent = state(trend: long, range: HistoryRange.fiveMinutes);
    expect(
      recent.groups.map((g) => g.component),
      contains(HardwareComponentId.gpu),
      reason: 'the GPU is in the last minute',
    );
    final gpuOnlyEarly = state(
      trend: const SensorTrend()
          .added(sampleAt(0, {Metrics.gpuEdge: 60}))
          .added(sampleAt(1200, {Metrics.cpuTctl: 50})),
      range: HistoryRange.fiveMinutes,
    );
    expect(gpuOnlyEarly.groups.map((g) => g.component), [
      HardwareComponentId.cpu,
    ]);
  });

  test('min, average, and max follow the range', () {
    final trend = longTrend(); // 20 min, Tctl = 40 + i % 30 per 10 s
    final five = state(trend: trend).groups.first.metrics.first;
    final hour = state(
      trend: trend,
      range: HistoryRange.oneHour,
    ).groups.first.metrics.first;

    expect(hour.stats.min, 40);
    expect(hour.stats.max, 69);
    expect(hour.stats.count, 120);
    // The last 5 minutes are the last 30 buckets (a full 0..29 cycle).
    expect((five.stats.min, five.stats.max), (40, 69));
    expect(five.stats.average, closeTo(54.5, 1e-9));
    expect(
      state(
        trend: trend,
        range: HistoryRange.oneHour,
      ).groups.first.metrics.first.points,
      hasLength(120),
    );
    expect(five.points, hasLength(30));
  });

  test('constants and unknown metrics are not listed; drives are', () {
    final trend = const SensorTrend().added(
      sampleAt(0, {
        Metrics.memUsed: 8e9,
        Metrics.memTotal: 32e9,
        Metrics.gpuVramTotal: 16e9,
        Metrics.ssdTemp('nvme1'): 40,
        Metrics.ssdTemp('nvme0'): 38,
        'made.up': 1,
      }),
    );
    final ui = state(trend: trend);
    expect(
      {
        for (final g in ui.groups)
          g.component: [for (final m in g.metrics) m.id],
      },
      {
        HardwareComponentId.memory: [Metrics.memUsed],
        HardwareComponentId.storage: ['ssd.nvme0', 'ssd.nvme1'],
      },
    );
  });

  test('fans that never turned are hidden, one that stopped is shown', () {
    final trend = const SensorTrend()
        .added(
          sampleAt(0, {
            'alv2.g0': 0,
            'board.fan.sys1': 0,
            'board.fan.sys2': 800,
            Metrics.gpuFan: 0,
            'board.fan.cpu': 0,
          }),
        )
        .added(
          sampleAt(600, {
            'alv2.g0': 0,
            'board.fan.sys1': 0,
            'board.fan.sys2': 0,
            Metrics.gpuFan: 0,
            'board.fan.cpu': 0,
          }),
        );
    final ui = state(trend: trend, range: HistoryRange.fiveMinutes);
    final ids = {
      for (final g in ui.groups)
        for (final m in g.metrics) m.id,
    };
    expect(
      ids,
      containsAll(['board.fan.sys2', Metrics.gpuFan, 'board.fan.cpu']),
    );
    expect(ids, isNot(contains('alv2.g0')));
    expect(ids, isNot(contains('board.fan.sys1')));
  });

  test('values are formatted in the user unit; now comes from the latest', () {
    final trend = const SensorTrend().added(sampleAt(0, {Metrics.cpuTctl: 50}));
    final latest = SensorSample.checked(historyBase, const {
      Metrics.cpuTctl: 55,
    });
    final en = AppStrings.en;
    final c = state(trend: trend, latest: latest).groups.single.metrics.single;
    expect(c.minText(en), '50 °C');
    expect(c.currentText(en), '55 °C');

    final f = state(
      trend: trend,
      unit: TemperatureUnit.fahrenheit,
      latest: latest,
    ).groups.single.metrics.single;
    expect(f.minText(en), '122 °F');
    expect(f.currentText(en), '131 °F');
  });

  test('now is a dash without a reading and named when implausible', () {
    final trend = const SensorTrend().added(sampleAt(0, {Metrics.cpuTctl: 50}));
    final en = AppStrings.en;
    expect(
      state(trend: trend).groups.single.metrics.single.currentText(en),
      '—',
    );
    final bad = SensorSample.checked(historyBase, const {Metrics.cpuTctl: 500});
    expect(
      state(
        trend: trend,
        latest: bad,
      ).groups.single.metrics.single.currentText(en),
      en.monitoring.invalidReading,
    );
  });

  test('the chart window ends with the newest bucket', () {
    final ui = state(trend: longTrend());
    final m = ui.groups.first.metrics.first;
    expect(m.windowEnd, ui.trend!.end);
    expect(m.windowEnd.difference(m.windowStart), const Duration(minutes: 5));
  });

  test('withRange keeps everything else', () {
    final ui = state(trend: longTrend()).withRange(HistoryRange.oneHour);
    expect(ui.range, HistoryRange.oneHour);
    expect(ui.trend, isNotNull);
  });
}
