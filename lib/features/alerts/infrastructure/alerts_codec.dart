// JSON codec for the alerts section.
//
// Reading tolerates missing, unknown, or wrongly typed keys: each invalid
// field falls back to its default, and a threshold outside its allowed range
// is clamped, so an old or hand-edited configuration never prevents the app
// from opening or sets an absurd limit.

import '../../../core/persistence/config_store.dart';
import '../domain/alert_kind.dart';
import '../domain/alert_threshold.dart';
import '../domain/alerts_config.dart';

AlertsConfig decodeAlerts(JsonMap json) {
  const defaults = AlertsConfig();
  bool flag(String key, bool fallback) {
    final value = json[key];
    return value is bool ? value : fallback;
  }

  AlertThreshold threshold(String key, AlertKind kind) {
    final fallback = defaults.thresholdOf(kind);
    final value = json[key];
    if (value is! Map) return fallback;
    final enabled = value['enabled'];
    final celsius = value['celsius'];
    return AlertThreshold(
      enabled: enabled is bool ? enabled : fallback.enabled,
      celsius: celsius is num && celsius.isFinite
          ? AlertsConfig.clampCelsius(kind, celsius.toDouble())
          : fallback.celsius,
    );
  }

  return AlertsConfig(
    enabled: flag('enabled', defaults.enabled),
    notifications: flag('notifications', defaults.notifications),
    cpu: threshold('cpu', AlertKind.cpuTemperature),
    gpu: threshold('gpu', AlertKind.gpuTemperature),
    ssd: threshold('ssd', AlertKind.ssdTemperature),
    fanAlerts: flag('fanAlerts', defaults.fanAlerts),
    deviceAlerts: flag('deviceAlerts', defaults.deviceAlerts),
    ssdHealthAlerts: flag('ssdHealthAlerts', defaults.ssdHealthAlerts),
  );
}

JsonMap encodeAlerts(AlertsConfig config) {
  JsonMap threshold(AlertThreshold t) => {
    'enabled': t.enabled,
    'celsius': t.celsius,
  };
  return {
    'enabled': config.enabled,
    'notifications': config.notifications,
    'cpu': threshold(config.cpu),
    'gpu': threshold(config.gpu),
    'ssd': threshold(config.ssd),
    'fanAlerts': config.fanAlerts,
    'deviceAlerts': config.deviceAlerts,
    'ssdHealthAlerts': config.ssdHealthAlerts,
  };
}
