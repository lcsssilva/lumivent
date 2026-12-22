import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../../fake_engine.dart';
import '../dashboard/dashboard_fixtures.dart';

/// The start of the first test bucket, a multiple of the bucket width.
final historyBase = DateTime.fromMillisecondsSinceEpoch(
  DateTime.utc(2026).millisecondsSinceEpoch,
);

/// A reading `seconds` after [historyBase].
SensorSample sampleAt(int seconds, Map<String, double> values) =>
    SensorSample(historyBase.add(Duration(seconds: seconds)), values);

/// A trend with one reading every 10 s for [minutes] minutes: CPU Tctl climbs
/// 40, 41, … and CPU usage is steady; the GPU edge only appears in the last
/// minute.
SensorTrend longTrend({int minutes = 20}) {
  var trend = const SensorTrend();
  final buckets = minutes * 6;
  for (var i = 0; i < buckets; i++) {
    trend = trend.added(
      sampleAt(i * 10, {
        Metrics.cpuTctl: 40.0 + i % 30,
        Metrics.cpuUsage: 20,
        if (i >= buckets - 6) Metrics.gpuEdge: 60,
      }),
    );
  }
  return trend;
}

ProviderContainer historyContainer(FakeEngine engine) =>
    dashboardContainer(engine);
