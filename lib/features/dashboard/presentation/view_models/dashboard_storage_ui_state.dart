import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart'
    show SsdHealth, formatTemp, healthLabel;
import '../../../preferences/preferences.dart' show TemperatureUnit;
import 'dashboard_tone.dart';

/// Storage card: how many NVMe drives there are, the hottest temperature, and
/// the worst health.
class DashboardStorageUiState {
  const DashboardStorageUiState({
    required this.loading,
    required this.stale,
    required this.unit,
    required this.driveCount,
    this.hottestCelsius,
    this.worstHealth,
  });

  /// The first SSD reading has not arrived.
  final bool loading;
  final bool stale;
  final TemperatureUnit unit;
  final int driveCount;

  /// Highest drive temperature in °C; `null` without any.
  final double? hottestCelsius;

  /// Lowest health among the drives with SMART data; `null` without any.
  final SsdHealth? worstHealth;

  /// The reading arrived and found no drive.
  bool get empty => !loading && driveCount == 0;

  DashboardTone get tone => stale
      ? DashboardTone.muted
      : switch (worstHealth) {
          SsdHealth.bad => DashboardTone.danger,
          SsdHealth.caution => DashboardTone.warning,
          _ => DashboardTone.normal,
        };

  String hottestText() => formatTemp(hottestCelsius, unit);

  /// The worst health label, or the "no SMART" word when no drive has data.
  String healthText(AppStrings strings) {
    final health = worstHealth;
    return health == null
        ? strings.monitoring.noSmart
        : healthLabel(health, strings);
  }

  /// [SsdHealth] with the lowest level of [healths]; `null` when empty.
  static SsdHealth? worstOf(Iterable<SsdHealth> healths) {
    SsdHealth? worst;
    for (final h in healths) {
      if (worst == null || h.index > worst.index) worst = h;
    }
    return worst;
  }

  @override
  bool operator ==(Object other) =>
      other is DashboardStorageUiState &&
      other.loading == loading &&
      other.stale == stale &&
      other.unit == unit &&
      other.driveCount == driveCount &&
      other.hottestCelsius == hottestCelsius &&
      other.worstHealth == worstHealth;

  @override
  int get hashCode => Object.hash(
    loading,
    stale,
    unit,
    driveCount,
    hottestCelsius,
    worstHealth,
  );
}
