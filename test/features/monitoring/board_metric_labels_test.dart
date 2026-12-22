import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  test('neutral board labels come from the catalogs in both languages', () {
    final g = BoardSensorLayout.generic;
    final t = g.temps[2];
    final f = g.fans[1];
    expect(
      AppStrings.en.monitoring.metricLabel(t.id, t.label),
      'Temperature 3',
    );
    expect(AppStrings.en.monitoring.metricLabel(f.id, f.label), 'Fan 2');
    expect(
      AppStrings.pt.monitoring.metricLabel(t.id, t.label),
      'Temperatura 3',
    );
    expect(AppStrings.pt.monitoring.metricLabel(f.id, f.label), 'Fan 2');
  });

  test('the pump label belongs only to the reference CPU_FAN ID', () {
    final m = AppStrings.pt.monitoring;
    expect(m.metricLabel('board.fan.cpu', 'x'), 'Bomba (CPU_FAN)');
    expect(m.metricLabel('board.fan1', 'Fan 1'), isNot(contains('Bomba')));
  });
}
