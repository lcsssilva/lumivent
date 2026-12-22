import 'hardware_component_ui_state.dart';
import 'hardware_outputs_ui_state.dart';
import 'hardware_readings_ui_state.dart';

/// The detail of one component, or the fact that the address names none.
///
/// The sections are separate values so each part of the screen rebuilds only
/// when its own part changes.
class HardwareDetailUiState {
  const HardwareDetailUiState({
    required this.slug,
    this.component,
    this.readings,
    this.outputs = const HardwareOutputsUiState(),
  });

  /// The id in the address, valid or not.
  final String slug;

  /// `null` when [slug] is not a component.
  final HardwareComponentUiState? component;
  final HardwareReadingsUiState? readings;
  final HardwareOutputsUiState outputs;

  bool get found => component != null;
}
