import 'metrics.dart';

/// Plausible physical range of each [MetricUnit]. A reading outside it came
/// from a misbehaving sensor or a bus glitch (255 °C, 140 % usage), so it is
/// reported as invalid instead of being shown, charted, or used by the fans.
///
/// The bounds are deliberately wide: they reject the impossible, not the
/// merely extreme (a throttling CPU at 105 °C is valid).
///
/// | Unit | Valid range |
/// |---|---|
/// | celsius | −40 … 150 |
/// | percent | 0 … 100 |
/// | rpm | 0 … 30000 |
/// | megahertz | 0 … 10000 |
/// | watts | 0 … 2000 |
/// | bytes | ≥ 0 (no upper bound) |
///
/// NaN and infinite values are never plausible.
extension MetricPlausibility on MetricUnit {
  /// Smallest plausible value.
  double get plausibleMin => switch (this) {
    MetricUnit.celsius => -40,
    _ => 0,
  };

  /// Largest plausible value ([double.infinity] when there is no bound).
  double get plausibleMax => switch (this) {
    MetricUnit.celsius => 150,
    MetricUnit.percent => 100,
    MetricUnit.rpm => 30000,
    MetricUnit.megahertz => 10000,
    MetricUnit.watts => 2000,
    MetricUnit.bytes => double.infinity,
  };

  bool isPlausible(double value) =>
      !value.isNaN &&
      value.isFinite &&
      value >= plausibleMin &&
      value <= plausibleMax;
}
