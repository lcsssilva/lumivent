import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart'
    show GpuFanState, MetricUnit, formatMetric;
import '../../../preferences/preferences.dart' show TemperatureUnit;

/// Which read-only fan a [ReadOnlyFanUiState] describes.
enum ReadOnlyFanKind { pump, header, gpu }

/// One fan Lumivent only reads: the AIO pump, a motherboard fan header, or
/// the GPU fan. A stopped fan (0 RPM), a fan with no reading, and an
/// implausible reading are three different things and read differently.
class ReadOnlyFanUiState {
  const ReadOnlyFanUiState({
    required this.kind,
    required this.metricId,
    required this.fallbackLabel,
    required this.rpm,
    this.invalid = false,
    this.gpuState = GpuFanState.unknown,
  });

  final ReadOnlyFanKind kind;

  /// Monitoring metric that carries the RPM.
  final String metricId;

  /// Technical name used when the catalog has none for [metricId].
  final String fallbackLabel;

  /// Latest RPM, `null` without a reading.
  final double? rpm;

  /// The latest sample flagged the reading as implausible.
  final bool invalid;

  /// GPU fan judged against the junction temperature (only for the GPU fan).
  final GpuFanState gpuState;

  /// The reading deserves attention: implausible, a stopped pump, or a GPU
  /// fan stopped while hot.
  bool get isFault =>
      invalid ||
      gpuState == GpuFanState.stoppedHot ||
      (kind == ReadOnlyFanKind.pump && rpm == 0);

  String label(AppStrings strings) => switch (kind) {
    ReadOnlyFanKind.gpu => strings.fans.gpuFanLabel,
    _ => strings.monitoring.metricLabel(metricId, fallbackLabel),
  };

  String text(AppStrings strings, TemperatureUnit unit) {
    if (invalid) return strings.monitoring.invalidReading;
    switch (gpuState) {
      case GpuFanState.zeroFan:
        return strings.monitoring.fanStoppedZeroFan;
      case GpuFanState.stoppedHot:
        return strings.monitoring.fanStoppedHot;
      case GpuFanState.unknown || GpuFanState.spinning:
    }
    final value = rpm;
    if (value == null) return strings.fans.noReading;
    if (value == 0) return strings.fans.fanStopped;
    return formatMetric(value, MetricUnit.rpm, unit, strings);
  }

  @override
  bool operator ==(Object other) =>
      other is ReadOnlyFanUiState &&
      other.kind == kind &&
      other.metricId == metricId &&
      other.rpm == rpm &&
      other.invalid == invalid &&
      other.gpuState == gpuState;

  @override
  int get hashCode => Object.hash(kind, metricId, rpm, invalid, gpuState);
}
