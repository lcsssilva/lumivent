import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_reading_ui_state.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  final sample = SensorSample.checked(DateTime(2026), {
    Metrics.cpuUsage: 40,
    Metrics.cpuTctl: 255,
  });

  test('a plausible metric carries its value', () {
    final r = DashboardReadingUiState.of(sample, Metrics.cpuUsage);
    expect(r.value, 40);
    expect(r.hasValue, isTrue);
    expect(r.invalid, isFalse);
    expect(r.missing, isFalse);
    expect(r.text(AppStrings.en, (v) => '${v.round()} x'), '40 x');
  });

  test('an implausible metric is named invalid, not shown as a number', () {
    final r = DashboardReadingUiState.of(sample, Metrics.cpuTctl);
    expect(r.value, isNull);
    expect(r.invalid, isTrue);
    expect(r.missing, isFalse);
    expect(r.text(AppStrings.en, (v) => 'never'), 'invalid');
    expect(r.text(AppStrings.pt, (v) => 'never'), 'inválido');
  });

  test('an absent metric or sample is a dash', () {
    for (final r in [
      DashboardReadingUiState.of(sample, Metrics.gpuEdge),
      DashboardReadingUiState.of(null, Metrics.cpuUsage),
      const DashboardReadingUiState.none(),
    ]) {
      expect(r.missing, isTrue);
      expect(r.text(AppStrings.en, (v) => 'never'), '—');
    }
  });

  test('equal readings compare equal', () {
    expect(const DashboardReadingUiState(1), const DashboardReadingUiState(1));
    expect(
      const DashboardReadingUiState(1).hashCode,
      const DashboardReadingUiState(1).hashCode,
    );
    expect(
      const DashboardReadingUiState(1),
      isNot(const DashboardReadingUiState(2)),
    );
    expect(
      const DashboardReadingUiState(null, invalid: true),
      isNot(const DashboardReadingUiState.none()),
    );
  });
}
