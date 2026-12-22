import 'package:flutter/foundation.dart' show listEquals;

import 'light_output_delivery.dart';
import 'light_output_state.dart';

class LightOutputStatus {
  const LightOutputStatus(
    this.state, {
    this.issue,
    this.args = const [],
    this.delivery = LightOutputDelivery.pending,
  });

  /// Whether the output family is ready. [LightOutputState.ok] means the
  /// driver is initialized and its last write was accepted, not that the
  /// current configuration was delivered: see [delivery].
  final LightOutputState state;

  /// Reason shown in the UI when [state] is not [LightOutputState.ok].
  final LightOutputIssue? issue;

  /// Optional technical detail for [issue] (not translated).
  final List<String> args;

  /// Whether the current configuration was written to a ready device. Always
  /// [LightOutputDelivery.pending] while [state] is not
  /// [LightOutputState.ok].
  final LightOutputDelivery delivery;

  @override
  bool operator ==(Object other) =>
      other is LightOutputStatus &&
      other.state == state &&
      other.issue == issue &&
      other.delivery == delivery &&
      listEquals(other.args, args);

  @override
  int get hashCode => Object.hash(state, issue, delivery, Object.hashAll(args));
}
