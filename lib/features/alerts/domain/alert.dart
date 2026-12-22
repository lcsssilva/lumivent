import 'package:freezed_annotation/freezed_annotation.dart';

import 'alert_area.dart';
import 'alert_key.dart';
import 'alert_severity.dart';

part 'alert.freezed.dart';

/// An alert that fired and has not cleared.
@freezed
abstract class Alert with _$Alert {
  const factory Alert({
    required AlertKey key,
    required AlertSeverity severity,
    required AlertArea area,

    /// When the alert fired (after its hold time).
    required DateTime since,

    /// Latest value of the condition (°C, rpm, bit mask), if it has one.
    double? value,

    /// The limit crossed (°C), for threshold alerts.
    double? threshold,

    /// Hardware or user-chosen name of the subject (an SSD model, a fan group
    /// name, a device model). Data, never translated.
    String? subjectName,
  }) = _Alert;
}
