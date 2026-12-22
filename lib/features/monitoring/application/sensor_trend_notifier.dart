import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/engine/engine_provider.dart';
import '../domain/sensor_trend.dart';
import 'messages/request_sensor_trend.dart';
import 'messages/sensor_trend_replay.dart';
import 'messages/sensors_updated.dart';

/// The one-hour trend for the History screen, `null` until the engine answers.
///
/// It is separate from [monitoringProvider]: the 1 Hz history consumers do not
/// change, and a trend update does not rebuild their screens. Nothing is
/// requested or folded until a screen reads it. After the replay, each live
/// sample is folded with the same domain function the engine uses, so both
/// sides hold equal buckets. Events arrive in order, so a sample that came
/// before the replay is already in it.
class SensorTrendNotifier extends Notifier<SensorTrend?> {
  @override
  SensorTrend? build() {
    final engine = ref.watch(engineProvider);
    final sub = engine.events.listen((e) {
      switch (e) {
        case SensorsUpdated(:final sample):
          final trend = state;
          if (trend != null) state = trend.added(sample);
        case SensorTrendReplay(:final trend):
          state = trend;
      }
    });
    ref.onDispose(sub.cancel);
    engine.send(const RequestSensorTrend());
    return null;
  }
}

final sensorTrendProvider = NotifierProvider<SensorTrendNotifier, SensorTrend?>(
  SensorTrendNotifier.new,
);
