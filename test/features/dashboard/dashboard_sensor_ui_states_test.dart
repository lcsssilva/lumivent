import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_cpu_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_gpu_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_memory_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_reading_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_tone.dart';
import 'package:lumivent/features/preferences/preferences.dart';

const _none = DashboardReadingUiState.none();
const _invalid = DashboardReadingUiState(null, invalid: true);
const _gib = 1 << 30;

DashboardCpuUiState _cpu({
  bool loading = false,
  bool stale = false,
  TemperatureUnit unit = TemperatureUnit.celsius,
  DashboardReadingUiState temp = const DashboardReadingUiState(52.4),
  List<double?> series = const [50, 52.4],
  DashboardReadingUiState usage = const DashboardReadingUiState(37.6),
  DashboardReadingUiState clock = const DashboardReadingUiState(4250),
}) => DashboardCpuUiState(
  loading: loading,
  stale: stale,
  unit: unit,
  temp: temp,
  tempSeries: series,
  usage: usage,
  clock: clock,
);

DashboardGpuUiState _gpu({
  bool stale = false,
  DashboardReadingUiState junction = const DashboardReadingUiState(61),
  DashboardReadingUiState usage = const DashboardReadingUiState(12),
  DashboardReadingUiState power = const DashboardReadingUiState(88.4),
  DashboardReadingUiState vramUsed = const DashboardReadingUiState(2.5 * _gib),
  DashboardReadingUiState vramTotal = const DashboardReadingUiState(
    16.0 * _gib,
  ),
}) => DashboardGpuUiState(
  loading: false,
  stale: stale,
  unit: TemperatureUnit.celsius,
  junction: junction,
  junctionSeries: const [60, 61],
  usage: usage,
  power: power,
  vramUsed: vramUsed,
  vramTotal: vramTotal,
);

DashboardMemoryUiState _memory({
  bool stale = false,
  DashboardReadingUiState used = const DashboardReadingUiState(8.0 * _gib),
  DashboardReadingUiState total = const DashboardReadingUiState(32.0 * _gib),
  List<DashboardReadingUiState> dimms = const [],
}) => DashboardMemoryUiState(
  loading: false,
  stale: stale,
  unit: TemperatureUnit.celsius,
  used: used,
  total: total,
  dimmTemps: dimms,
);

void main() {
  group('CPU', () {
    test('formats temperature, usage, and clock for the catalog', () {
      expect(_cpu().tempText(AppStrings.en), '52 °C');
      expect(_cpu().usageText(AppStrings.en), '38 %');
      expect(_cpu().clockText(AppStrings.en), '4.25 GHz');
      expect(_cpu().clockText(AppStrings.pt), '4,25 GHz');
    });

    test('the temperature follows the user unit', () {
      expect(
        _cpu(
          unit: TemperatureUnit.fahrenheit,
          temp: const DashboardReadingUiState(50),
        ).tempText(AppStrings.en),
        '122 °F',
      );
    });

    test('a missing metric is a dash and an invalid one is named', () {
      final c = _cpu(temp: _none, usage: _invalid, clock: _none);
      expect(c.tempText(AppStrings.en), '—');
      expect(c.usageText(AppStrings.en), 'invalid');
      expect(c.clockText(AppStrings.en), '—');
    });

    test('tone: stale is muted, invalid is a warning, else normal', () {
      expect(_cpu().tone, DashboardTone.normal);
      expect(_cpu(stale: true).tone, DashboardTone.muted);
      expect(_cpu(temp: _invalid).tone, DashboardTone.warning);
      expect(_cpu(stale: true, temp: _invalid).tone, DashboardTone.muted);
    });

    test('equality covers the series', () {
      expect(_cpu(), _cpu());
      expect(_cpu().hashCode, _cpu().hashCode);
      expect(_cpu(), isNot(_cpu(series: const [50, 53])));
      expect(_cpu(), isNot(_cpu(stale: true)));
    });
  });

  group('GPU', () {
    test('formats junction, usage, power, and VRAM', () {
      expect(_gpu().junctionText(AppStrings.en), '61 °C');
      expect(_gpu().usageText(AppStrings.en), '12 %');
      expect(_gpu().powerText(AppStrings.en), '88 W');
      expect(_gpu().vramText(AppStrings.en), '2.5 / 16.0 GiB');
      expect(_gpu().vramText(AppStrings.pt), '2,5 / 16,0 GiB');
    });

    test('VRAM needs both readings', () {
      expect(_gpu(vramTotal: _none).vramText(AppStrings.en), '—');
      expect(_gpu(vramUsed: _none).vramText(AppStrings.en), '—');
      expect(_gpu(vramUsed: _invalid).vramText(AppStrings.en), 'invalid');
    });

    test('tone follows staleness and an invalid junction', () {
      expect(_gpu().tone, DashboardTone.normal);
      expect(_gpu(stale: true).tone, DashboardTone.muted);
      expect(_gpu(junction: _invalid).tone, DashboardTone.warning);
    });

    test('equality compares every reading', () {
      expect(_gpu(), _gpu());
      expect(_gpu().hashCode, _gpu().hashCode);
      expect(_gpu(), isNot(_gpu(power: const DashboardReadingUiState(90))));
    });
  });

  group('Memory', () {
    test('derives the share in use and the texts', () {
      final m = _memory();
      expect(m.percent, 25);
      expect(m.usedText(AppStrings.en), '8.0 GiB');
      expect(m.ofTotalText(AppStrings.en), 'of 32.0 GiB · 25 %');
    });

    test('without both readings there is no share or caption', () {
      for (final m in [
        _memory(total: _none),
        _memory(used: _invalid),
        _memory(total: const DashboardReadingUiState(0)),
      ]) {
        expect(m.percent, isNull);
        expect(m.ofTotalText(AppStrings.en), isNull);
      }
      expect(_memory(used: _invalid).usedText(AppStrings.en), 'invalid');
      expect(_memory(used: _none).usedText(AppStrings.en), '—');
    });

    test('the module temperature is the hottest valid one', () {
      final m = _memory(
        dimms: const [DashboardReadingUiState(41), DashboardReadingUiState(44)],
      );
      expect(m.hasDimmTemps, isTrue);
      expect(m.dimmTempText(AppStrings.en), '44 °C');
    });

    test('modules that answer invalid are named; none reported is absent', () {
      final invalid = _memory(dimms: const [_invalid]);
      expect(invalid.hasDimmTemps, isTrue);
      expect(invalid.dimmTempText(AppStrings.en), 'invalid');
      expect(_memory().hasDimmTemps, isFalse);
      expect(_memory(dimms: const [_none]).hasDimmTemps, isFalse);
      expect(_memory(dimms: const [_none]).dimmTempText(AppStrings.en), '—');
    });

    test('tone and equality', () {
      expect(_memory().tone, DashboardTone.normal);
      expect(_memory(stale: true).tone, DashboardTone.muted);
      expect(_memory(used: _invalid).tone, DashboardTone.warning);
      expect(_memory(), _memory());
      expect(_memory().hashCode, _memory().hashCode);
      expect(
        _memory(dimms: const [DashboardReadingUiState(40)]),
        isNot(_memory()),
      );
    });
  });
}
