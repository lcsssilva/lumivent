import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../monitoring/monitoring.dart'
    show monitoringProvider, sensorTrendProvider, sensorsStaleProvider;
import '../../../preferences/preferences.dart' show preferencesProvider;
import 'history_range.dart';
import 'history_ui_state.dart';

/// Presentation state of the History screen: the trend of the application
/// and the range the user picked. The range is kept here so it survives the
/// rebuilds that every new sample causes.
class HistoryViewModel extends Notifier<HistoryUiState> {
  HistoryRange _range = HistoryRange.fiveMinutes;

  @override
  HistoryUiState build() => HistoryUiState(
    trend: ref.watch(sensorTrendProvider),
    range: _range,
    temperatureUnit: ref.watch(
      preferencesProvider.select((p) => p.temperatureUnit),
    ),
    latest: ref.watch(monitoringProvider.select((m) => m.latest)),
    stale: ref.watch(sensorsStaleProvider),
  );

  void selectRange(HistoryRange range) {
    _range = range;
    state = state.withRange(range);
  }
}

final historyViewModelProvider =
    NotifierProvider.autoDispose<HistoryViewModel, HistoryUiState>(
      HistoryViewModel.new,
    );
