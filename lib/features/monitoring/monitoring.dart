/// Monitoring module: sensors (hwmon, /proc, cpufreq, AL V2 hub) with 5 minutes
/// of history and NVMe SSD health. Public API: other modules import only this file.
library;

export 'application/monitoring_notifier.dart'
    show MonitoringNotifier, monitoringProvider;
export 'application/sensors_stale_notifier.dart' show sensorsStaleProvider;
export 'application/sensor_trend_notifier.dart'
    show SensorTrendNotifier, sensorTrendProvider;
export 'application/monitoring_state.dart' show MonitoringState;
export 'application/monitoring_engine_module.dart' show MonitoringEngineModule;
export 'application/messages/request_sensor_history.dart'
    show RequestSensorHistory;
export 'application/messages/request_sensor_trend.dart' show RequestSensorTrend;
export 'application/messages/sensor_trend_replay.dart' show SensorTrendReplay;
export 'application/messages/sensor_history_replay.dart'
    show SensorHistoryReplay;
export 'application/messages/sensors_updated.dart' show SensorsUpdated;
export 'application/messages/ssds_updated.dart' show SsdsUpdated;
export 'domain/board_sensor_layout.dart' show BoardSensorLayout;
export 'domain/metric_def.dart' show MetricDef;
export 'domain/metrics.dart' show MetricUnit, Metrics;
export 'domain/sensor_history.dart' show SensorHistory;
export 'domain/metric_plausibility.dart' show MetricPlausibility;
export 'domain/metric_stats.dart' show MetricStats;
export 'domain/sensor_trend.dart' show SensorTrend;
export 'domain/sensor_trend_bucket.dart' show SensorTrendBucket;
export 'domain/sensor_trend_point.dart' show SensorTrendPoint;
export 'domain/sensor_sample.dart'
    show SensorSample, sensorSamplePeriod, sensorStaleAfter;
export 'domain/sensor_source.dart' show SensorSource;
export 'domain/nvme_smart_log.dart' show NvmeSmartLog;
export 'domain/ssd.dart' show SsdErrorKind, SsdHealth;
export 'domain/ssd_info.dart' show SsdInfo;
export 'domain/ssd_reader.dart' show SsdReader;
export 'domain/ssd_smart_error.dart' show SsdSmartError;
export 'domain/gpu_fan.dart' show GpuFanState, gpuFanState;
export 'presentation/sensor_format.dart'
    show
        dash,
        formatGiB,
        formatMetric,
        formatStorage,
        formatTemp,
        fromUnit,
        healthLabel,
        toUnit;
export 'presentation/ssd_health_color.dart' show ssdHealthColor;
export 'presentation/widgets/topbar_sensors.dart' show TopbarSensors;
