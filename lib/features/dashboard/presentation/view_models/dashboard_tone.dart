/// Meaning of a value on the dashboard. The widgets map it to a semantic
/// color, so the rules that decide it stay pure and testable.
enum DashboardTone {
  /// Working as expected.
  normal,

  /// Needs attention: an invalid reading, a fallback, an unavailable output.
  warning,

  /// Failing: a stopped hot fan, an unavailable hub, a failed drive.
  danger,

  /// Not current or not connected: stale values, no reading.
  muted,
}
