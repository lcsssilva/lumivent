import 'package:freezed_annotation/freezed_annotation.dart';

part 'alert_threshold.freezed.dart';

/// A temperature limit, always stored in °C and shown in the user's unit.
@freezed
abstract class AlertThreshold with _$AlertThreshold {
  const factory AlertThreshold({
    @Default(true) bool enabled,
    required double celsius,
  }) = _AlertThreshold;
}
