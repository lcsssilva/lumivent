import '../../monitoring/monitoring.dart' show Metrics, SensorHistory;

/// Whether hub port [group] has a fan: its tachometer read above zero in
/// [history]. An empty port reads 0 rpm like a stopped fan, and the configured
/// fan quantity starts from factory values that describe no particular
/// machine, so only a measured turn counts. A fan that turned and then stopped
/// still counts for as long as the app runs.
bool hubPortHasFan(SensorHistory history, int group) =>
    history.everPositive(Metrics.alv2Rpm(group));
