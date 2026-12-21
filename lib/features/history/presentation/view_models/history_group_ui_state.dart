import '../../../hardware/hardware.dart' show HardwareComponentId;
import 'history_metric_ui_state.dart';

/// The metrics of one component that have readings in the range.
class HistoryGroupUiState {
  const HistoryGroupUiState({required this.component, required this.metrics});

  final HardwareComponentId component;
  final List<HistoryMetricUiState> metrics;
}
