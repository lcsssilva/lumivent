import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_cooling_group_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_cooling_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_reading_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_tone.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/preferences.dart';

const _none = DashboardReadingUiState.none();
const _invalid = DashboardReadingUiState(null, invalid: true);

DashboardCoolingGroupUiState _group({
  int group = 1,
  String name = '',
  DashboardReadingUiState rpm = const DashboardReadingUiState(1200),
  int? duty = 60,
  bool failsafe = false,
}) => DashboardCoolingGroupUiState(
  group: group,
  name: name,
  rpm: rpm,
  duty: duty,
  failsafe: failsafe,
);

DashboardCoolingUiState _cooling({
  bool stale = false,
  List<DashboardCoolingGroupUiState>? groups,
  bool? hubOk = true,
  DashboardReadingUiState pump = const DashboardReadingUiState(2700),
  DashboardReadingUiState gpuFan = const DashboardReadingUiState(1500),
  GpuFanState gpuFanState = GpuFanState.spinning,
}) => DashboardCoolingUiState(
  stale: stale,
  unit: TemperatureUnit.celsius,
  groups: groups ?? [_group()],
  hubOk: hubOk,
  pump: pump,
  gpuFan: gpuFan,
  gpuFanState: gpuFanState,
);

void main() {
  group('hub group', () {
    test('the label is the user name or the default group name', () {
      expect(_group(name: 'Front').label(AppStrings.en), 'Front');
      expect(_group(name: '  ').label(AppStrings.en), 'Group 1');
      expect(_group().label(AppStrings.pt), 'Grupo 1');
    });

    test('a stopped fan, a missing reading, and an invalid one differ', () {
      final stopped = _group(rpm: const DashboardReadingUiState(0));
      expect(stopped.stopped, isTrue);
      expect(
        stopped.rpmText(AppStrings.en, TemperatureUnit.celsius),
        'Stopped',
      );
      expect(stopped.tone, DashboardTone.normal);

      final absent = _group(rpm: _none);
      expect(absent.stopped, isFalse);
      expect(
        absent.rpmText(AppStrings.en, TemperatureUnit.celsius),
        'No reading',
      );
      expect(absent.tone, DashboardTone.muted);

      final invalid = _group(rpm: _invalid);
      expect(
        invalid.rpmText(AppStrings.en, TemperatureUnit.celsius),
        'invalid',
      );
      expect(invalid.tone, DashboardTone.warning);

      expect(
        _group().rpmText(AppStrings.en, TemperatureUnit.celsius),
        '1,200 rpm',
      );
      expect(
        _group().rpmText(AppStrings.pt, TemperatureUnit.celsius),
        '1.200 rpm',
      );
    });

    test('the detail is the safe-speed fallback, else the duty', () {
      expect(_group().detailText(AppStrings.en), '60 % duty');
      expect(_group(duty: null).detailText(AppStrings.en), isNull);
      final safe = _group(failsafe: true, duty: 70);
      expect(safe.detailText(AppStrings.en), 'Safe speed');
      expect(safe.tone, DashboardTone.warning);
    });

    test('equality compares every field', () {
      expect(_group(), _group());
      expect(_group().hashCode, _group().hashCode);
      expect(_group(), isNot(_group(duty: 61)));
      expect(_group(), isNot(_group(failsafe: true)));
    });
  });

  group('cooling', () {
    test('empty when no group has a fan', () {
      expect(_cooling(groups: const []).empty, isTrue);
      expect(_cooling().empty, isFalse);
    });

    test('tone: stale muted, hub or hot GPU fan danger, failsafe warning', () {
      expect(_cooling().tone, DashboardTone.normal);
      expect(_cooling(stale: true).tone, DashboardTone.muted);
      expect(_cooling(hubOk: false).tone, DashboardTone.danger);
      expect(_cooling(hubOk: null).tone, DashboardTone.normal);
      expect(
        _cooling(gpuFanState: GpuFanState.stoppedHot).tone,
        DashboardTone.danger,
      );
      expect(
        _cooling(groups: [_group(failsafe: true)]).tone,
        DashboardTone.warning,
      );
    });

    test('the pump reads stopped, absent, or invalid distinctly', () {
      expect(_cooling().pumpText(AppStrings.en), '2,700 rpm');
      expect(_cooling().pumpTone, DashboardTone.normal);

      final stopped = _cooling(pump: const DashboardReadingUiState(0));
      expect(stopped.pumpText(AppStrings.en), 'Stopped');
      expect(stopped.pumpTone, DashboardTone.warning);

      final absent = _cooling(pump: _none);
      expect(absent.pumpText(AppStrings.en), 'No reading');
      expect(absent.pumpTone, DashboardTone.muted);

      final invalid = _cooling(pump: _invalid);
      expect(invalid.pumpText(AppStrings.en), 'invalid');
      expect(invalid.pumpTone, DashboardTone.warning);
    });

    test('the GPU fan separates zero-fan, hot stop, and no reading', () {
      expect(_cooling().gpuFanText(AppStrings.en), '1,500 rpm');
      expect(_cooling().gpuFanTone, DashboardTone.normal);

      final zero = _cooling(
        gpuFan: const DashboardReadingUiState(0),
        gpuFanState: GpuFanState.zeroFan,
      );
      expect(zero.gpuFanText(AppStrings.en), 'stopped (zero-fan)');
      expect(zero.gpuFanTone, DashboardTone.normal);

      final hot = _cooling(
        gpuFan: const DashboardReadingUiState(0),
        gpuFanState: GpuFanState.stoppedHot,
      );
      expect(hot.gpuFanText(AppStrings.en), 'stopped (hot GPU!)');
      expect(hot.gpuFanTone, DashboardTone.danger);

      final absent = _cooling(gpuFan: _none, gpuFanState: GpuFanState.unknown);
      expect(absent.gpuFanText(AppStrings.en), 'No reading');
      expect(absent.gpuFanTone, DashboardTone.muted);

      final invalid = _cooling(
        gpuFan: _invalid,
        gpuFanState: GpuFanState.unknown,
      );
      expect(invalid.gpuFanText(AppStrings.en), 'invalid');
      expect(invalid.gpuFanTone, DashboardTone.warning);
    });

    test('equality covers the groups', () {
      expect(_cooling(), _cooling());
      expect(_cooling().hashCode, _cooling().hashCode);
      expect(_cooling(), isNot(_cooling(groups: [_group(duty: 10)])));
      expect(_cooling(), isNot(_cooling(hubOk: false)));
    });
  });
}
