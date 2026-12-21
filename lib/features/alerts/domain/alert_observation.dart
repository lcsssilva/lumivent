import 'alert_area.dart';
import 'alert_condition.dart';
import 'alert_key.dart';

/// The verdict on one condition at one instant, before any timing is applied.
class AlertObservation {
  const AlertObservation({
    required this.key,
    required this.condition,
    required this.area,
    this.value,
    this.threshold,
    this.subjectName,
  });

  final AlertKey key;
  final AlertCondition condition;
  final AlertArea area;
  final double? value;
  final double? threshold;
  final String? subjectName;
}
