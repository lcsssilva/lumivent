import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/history/presentation/history_labels.dart';
import 'package:lumivent/features/history/presentation/view_models/history_range.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  final en = AppStrings.en;
  final pt = AppStrings.pt;

  test('range labels come from the catalog', () {
    expect(rangeLabel(en, HistoryRange.fiveMinutes), en.history.range5Minutes);
    expect(
      rangeLabel(en, HistoryRange.fifteenMinutes),
      en.history.range15Minutes,
    );
    expect(rangeLabel(en, HistoryRange.oneHour), en.history.range1Hour);
    expect(
      rangeLabel(pt, HistoryRange.fifteenMinutes),
      pt.history.range15Minutes,
    );
  });

  test('known metric ids map to the history card labels', () {
    final expected = <String, String>{
      Metrics.cpuTctl: en.history.cpuTctl,
      Metrics.cpuTccd1: en.history.cpuCcd1,
      Metrics.cpuClock: en.history.clock,
      Metrics.gpuClock: en.history.clock,
      Metrics.cpuUsage: en.history.usage,
      Metrics.gpuUsage: en.history.usage,
      Metrics.gpuEdge: en.history.gpuEdge,
      Metrics.gpuJunction: en.history.gpuJunction,
      Metrics.gpuMem: en.history.gpuMemory,
      Metrics.gpuFan: en.history.gpuFan,
      Metrics.gpuPower: en.history.gpuPower,
      Metrics.gpuVramUsed: en.history.videoMemoryUsed,
      Metrics.memUsed: en.history.memoryUsed,
    };
    for (final MapEntry(key: id, value: label) in expected.entries) {
      expect(metricLabel(en, id), label, reason: id);
    }
  });

  test('module, hub group, and SSD ids are named from their numbers', () {
    expect(metricLabel(en, Metrics.dimmTemp(2)), en.history.dimmTemperature(2));
    expect(metricLabel(en, Metrics.alv2Rpm(3)), en.common.groupName(3));
    expect(metricLabel(en, Metrics.ssdTemp('nvme1')), 'Temperature (nvme1)');
  });

  test('known board metrics use the monitoring board labels', () {
    final temp = BoardSensorLayout.knownTemps.first;
    final fan = BoardSensorLayout.knownFans.first;
    expect(
      metricLabel(en, temp.id),
      en.monitoring.metricLabel(temp.id, temp.label),
    );
    expect(
      metricLabel(en, fan.id),
      en.monitoring.metricLabel(fan.id, fan.label),
    );
  });

  test('unrecognized or malformed ids are returned as-is', () {
    expect(metricLabel(en, 'made.up'), 'made.up');
    expect(metricLabel(en, 'mem.dimmx'), 'mem.dimmx');
    expect(metricLabel(en, 'alv2.gx'), 'alv2.gx');
  });
}
