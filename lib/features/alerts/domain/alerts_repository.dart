import 'alerts_config.dart';

/// Persistence port for the alert settings.
abstract interface class AlertsRepository {
  AlertsConfig load();
  Future<void> save(AlertsConfig config);
}
