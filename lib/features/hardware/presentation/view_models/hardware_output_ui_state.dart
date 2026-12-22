import 'package:flutter/foundation.dart' show listEquals;

import '../../../lighting/lighting.dart'
    show LightDeviceId, LightOutputIssue, LightOutputState;

/// The last output status of one lighting device of a component.
class HardwareOutputUiState {
  const HardwareOutputUiState({
    required this.device,
    required this.state,
    this.issue,
    this.args = const [],
  });

  final LightDeviceId device;
  final LightOutputState state;
  final LightOutputIssue? issue;
  final List<String> args;

  @override
  bool operator ==(Object other) =>
      other is HardwareOutputUiState &&
      other.device == device &&
      other.state == state &&
      other.issue == issue &&
      listEquals(other.args, args);

  @override
  int get hashCode => Object.hash(device, state, issue, Object.hashAll(args));
}
