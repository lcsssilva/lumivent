import '../../../../core/engine/engine_event.dart';
import '../../domain/sensor_trend.dart';
import 'request_sensor_trend.dart';

/// Response to [RequestSensorTrend]: up to one hour of reduced readings,
/// closed buckets and the open one.
class SensorTrendReplay extends EngineEvent {
  const SensorTrendReplay(this.trend);
  final SensorTrend trend;
}
