import 'package:lumivent/features/alerts/alerts.dart';

/// Keeps the alert settings in memory and counts the saves.
class MemoryAlertsRepository implements AlertsRepository {
  MemoryAlertsRepository([this.config = const AlertsConfig()]);

  AlertsConfig config;
  int saves = 0;

  @override
  AlertsConfig load() => config;

  @override
  Future<void> save(AlertsConfig c) async {
    config = c;
    saves++;
  }
}
