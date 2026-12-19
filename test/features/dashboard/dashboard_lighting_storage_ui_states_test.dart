import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_lighting_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_storage_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_tone.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/preferences.dart';

DashboardLightingUiState _lighting({
  bool argbOff = false,
  String effectId = 'rainbowWave',
  String effectTitle = 'Rainbow',
  bool hasStatus = true,
  int total = 6,
  int available = 6,
  int unavailable = 0,
}) => DashboardLightingUiState(
  argbOff: argbOff,
  effectId: effectId,
  effectTitle: effectTitle,
  brightnessPercent: 80,
  hasStatus: hasStatus,
  total: total,
  available: available,
  unavailable: unavailable,
);

DashboardStorageUiState _storage({
  bool loading = false,
  bool stale = false,
  TemperatureUnit unit = TemperatureUnit.celsius,
  int count = 2,
  double? hottest = 47.6,
  SsdHealth? worst = SsdHealth.good,
}) => DashboardStorageUiState(
  loading: loading,
  stale: stale,
  unit: unit,
  driveCount: count,
  hottestCelsius: hottest,
  worstHealth: worst,
);

void main() {
  group('lighting', () {
    test('waits for the engine status, then lists outputs or is empty', () {
      final waiting = _lighting(hasStatus: false, total: 0, available: 0);
      expect(waiting.waiting, isTrue);
      expect(waiting.empty, isFalse);

      final empty = _lighting(total: 0, available: 0);
      expect(empty.waiting, isFalse);
      expect(empty.empty, isTrue);

      expect(_lighting().waiting, isFalse);
      expect(_lighting().empty, isFalse);
    });

    test('tone: off is muted, an unavailable output a warning', () {
      expect(_lighting().tone, DashboardTone.normal);
      expect(_lighting(argbOff: true).tone, DashboardTone.muted);
      expect(
        _lighting(available: 5, unavailable: 1).tone,
        DashboardTone.warning,
      );
      expect(
        _lighting(argbOff: true, available: 5, unavailable: 1).tone,
        DashboardTone.muted,
      );
    });

    test('a native effect uses the catalog label, else the title', () {
      expect(_lighting().effectText(AppStrings.en), 'Rainbow wave');
      expect(_lighting().effectText(AppStrings.pt), isNot('Rainbow'));
      expect(
        _lighting(
          effectId: 'html:neon',
          effectTitle: 'Neon',
        ).effectText(AppStrings.en),
        'Neon',
      );
    });

    test('equality compares every field', () {
      expect(_lighting(), _lighting());
      expect(_lighting().hashCode, _lighting().hashCode);
      expect(_lighting(), isNot(_lighting(available: 5, unavailable: 1)));
      expect(_lighting(), isNot(_lighting(argbOff: true)));
    });
  });

  group('storage', () {
    test('loading until the first SSD reading, empty when there is none', () {
      final loading = _storage(loading: true, count: 0, hottest: null);
      expect(loading.loading, isTrue);
      expect(loading.empty, isFalse);

      final none = _storage(count: 0, hottest: null, worst: null);
      expect(none.empty, isTrue);
      expect(_storage().empty, isFalse);
    });

    test('shows the hottest temperature in the user unit', () {
      expect(_storage().hottestText(), '48 °C');
      expect(
        _storage(unit: TemperatureUnit.fahrenheit, hottest: 50).hottestText(),
        '122 °F',
      );
      expect(_storage(hottest: null).hottestText(), '—');
    });

    test('the health is the worst label, or "no SMART" without data', () {
      expect(
        _storage(worst: SsdHealth.good).healthText(AppStrings.en),
        isNotEmpty,
      );
      expect(
        _storage(worst: SsdHealth.bad).healthText(AppStrings.en),
        AppStrings.en.monitoring.healthBad,
      );
      expect(
        _storage(worst: null).healthText(AppStrings.en),
        AppStrings.en.monitoring.noSmart,
      );
    });

    test('worstOf picks the lowest health', () {
      expect(DashboardStorageUiState.worstOf(const []), isNull);
      expect(
        DashboardStorageUiState.worstOf(const [
          SsdHealth.good,
          SsdHealth.bad,
          SsdHealth.caution,
        ]),
        SsdHealth.bad,
      );
      expect(
        DashboardStorageUiState.worstOf(const [
          SsdHealth.good,
          SsdHealth.caution,
        ]),
        SsdHealth.caution,
      );
    });

    test('tone maps health, and stale is muted', () {
      expect(_storage().tone, DashboardTone.normal);
      expect(_storage(worst: null).tone, DashboardTone.normal);
      expect(_storage(worst: SsdHealth.caution).tone, DashboardTone.warning);
      expect(_storage(worst: SsdHealth.bad).tone, DashboardTone.danger);
      expect(
        _storage(stale: true, worst: SsdHealth.bad).tone,
        DashboardTone.muted,
      );
    });

    test('equality compares every field', () {
      expect(_storage(), _storage());
      expect(_storage().hashCode, _storage().hashCode);
      expect(_storage(), isNot(_storage(hottest: 50)));
      expect(_storage(), isNot(_storage(worst: SsdHealth.bad)));
    });
  });
}
