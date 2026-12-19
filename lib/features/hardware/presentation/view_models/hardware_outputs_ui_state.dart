import 'package:flutter/foundation.dart' show listEquals;

import 'hardware_output_ui_state.dart';

/// Lighting outputs of a component: whether the engine reported them yet and
/// what each reported.
class HardwareOutputsUiState {
  const HardwareOutputsUiState({this.known = false, this.outputs = const []});

  /// The engine has reported the output status at least once.
  final bool known;
  final List<HardwareOutputUiState> outputs;

  @override
  bool operator ==(Object other) =>
      other is HardwareOutputsUiState &&
      other.known == known &&
      listEquals(other.outputs, outputs);

  @override
  int get hashCode => Object.hash(known, Object.hashAll(outputs));
}
