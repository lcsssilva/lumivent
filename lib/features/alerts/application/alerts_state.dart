import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/alert.dart';
import '../domain/alert_record.dart';
import '../domain/alerts_config.dart';

part 'alerts_state.freezed.dart';

/// Settings, active alerts, and the history of this session.
@freezed
abstract class AlertsState with _$AlertsState {
  const factory AlertsState({
    required AlertsConfig config,

    /// Most severe first, then oldest first.
    @Default(<Alert>[]) List<Alert> active,

    /// Cleared alerts of this session, newest first, at most
    /// [AlertsNotifier.historyCapacity]. Never persisted.
    @Default(<AlertRecord>[]) List<AlertRecord> history,
  }) = _AlertsState;
}
