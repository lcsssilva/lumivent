import 'alert.dart';

/// Result of one evaluation.
class AlertChanges {
  const AlertChanges({
    required this.active,
    this.fired = const [],
    this.resolved = const [],
    this.nextDeadline,
  });

  /// Every active alert, most severe first, then oldest first.
  final List<Alert> active;

  /// Alerts that fired in this evaluation (one notification each).
  final List<Alert> fired;

  /// Alerts that cleared in this evaluation.
  final List<Alert> resolved;

  /// The next instant at which time alone changes the outcome (a hold or a
  /// clear delay ends); `null` when nothing is waiting.
  final DateTime? nextDeadline;
}
