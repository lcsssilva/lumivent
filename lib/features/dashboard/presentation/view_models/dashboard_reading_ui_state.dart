import '../../../../core/i18n/app_strings.dart';
import '../../../monitoring/monitoring.dart' show SensorSample, dash;

/// One metric of the latest sample: a plausible value, an implausible one
/// (named as invalid, never shown as a number), or no reading.
class DashboardReadingUiState {
  const DashboardReadingUiState(this.value, {this.invalid = false});

  const DashboardReadingUiState.none() : value = null, invalid = false;

  /// The reading of metric [id] in [sample] (`null` before the first sample).
  factory DashboardReadingUiState.of(SensorSample? sample, String id) {
    if (sample == null) return const DashboardReadingUiState.none();
    if (sample.isInvalid(id)) {
      return const DashboardReadingUiState(null, invalid: true);
    }
    return DashboardReadingUiState(sample[id]);
  }

  final double? value;

  /// The sensor answered a value outside its plausible range.
  final bool invalid;

  bool get hasValue => value != null;

  /// No value and no invalid answer: the metric is absent.
  bool get missing => value == null && !invalid;

  /// The value through [format]; the invalid word or a dash otherwise.
  String text(AppStrings strings, String Function(double value) format) =>
      invalid
      ? strings.monitoring.invalidReading
      : value == null
      ? dash
      : format(value!);

  @override
  bool operator ==(Object other) =>
      other is DashboardReadingUiState &&
      other.value == value &&
      other.invalid == invalid;

  @override
  int get hashCode => Object.hash(value, invalid);
}
