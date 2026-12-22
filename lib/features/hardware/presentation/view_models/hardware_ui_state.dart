import 'package:flutter/foundation.dart' show listEquals;

import 'hardware_component_ui_state.dart';

/// The Hardware list: every component and the programs that compete for the
/// devices.
class HardwareUiState {
  const HardwareUiState({
    required this.components,
    this.conflicts = const [],
    this.stale = false,
  });

  final List<HardwareComponentUiState> components;

  /// Running programs that compete for the same devices.
  final List<String> conflicts;

  /// Sampling stopped: the sensor values are old.
  final bool stale;

  @override
  bool operator ==(Object other) =>
      other is HardwareUiState &&
      other.stale == stale &&
      listEquals(other.conflicts, conflicts) &&
      listEquals(other.components, components);

  @override
  int get hashCode =>
      Object.hash(stale, Object.hashAll(conflicts), Object.hashAll(components));
}
