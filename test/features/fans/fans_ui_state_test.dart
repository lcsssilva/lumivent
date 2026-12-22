import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/fans/presentation/view_models/fans_ui_state.dart';
import 'package:lumivent/features/fans/presentation/view_models/read_only_fan_ui_state.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/preferences.dart';

import '../hardware/hardware_fixtures.dart';

final _pumpId = Metrics.boardFans.first.id;

FansUiState _ui({
  Map<String, double> reading = const {},
  Set<String> invalid = const {},
  List<Map<String, double>> earlier = const [],
  bool? hubOk,
  List<FanGroupStatus> groups = const [],
  DeviceInfo? hub,
  bool stale = false,
  int? selectedGroup,
  FansConfig? config,
}) => FansUiState(
  config: config ?? FansConfig.defaults(),
  history: SensorHistory.from([
    for (final values in earlier) SensorSample(DateTime(2026), values),
    SensorSample(DateTime(2026), reading, invalid: invalid),
  ]),
  status: hubOk == null && groups.isEmpty
      ? null
      : FansStatus(groups, hubOk: hubOk ?? true),
  temperatureUnit: TemperatureUnit.celsius,
  selectedGroup: selectedGroup,
  hubDevice: hub,
  stale: stale,
);

DeviceInfo _hub({
  DeviceStatus status = DeviceStatus.ok,
  Set<DeviceCapability>? capabilities,
}) => deviceOf(DeviceKind.fans, status: status, capabilities: capabilities);

void main() {
  group('hub controls', () {
    test('are on while neither the loop nor the scan is known', () {
      expect(_ui().hubControlsEnabled, isTrue);
      expect(_ui().hubUnusable, isFalse);
    });

    test('are on when the loop reports the hub answering', () {
      expect(_ui(hubOk: true).hubControlsEnabled, isTrue);
      // An outdated scan that says missing never locks a working hub.
      expect(
        _ui(
          hubOk: true,
          hub: _hub(status: DeviceStatus.missing),
        ).hubControlsEnabled,
        isTrue,
      );
    });

    test('are on when the scan says the hub can set fan speed', () {
      expect(_ui(hub: _hub()).hubControlsEnabled, isTrue);
      // The loop reported a failed cycle, but the scan says it works.
      expect(_ui(hubOk: false, hub: _hub()).hubControlsEnabled, isTrue);
    });

    test('are off when the hub is known to be unusable', () {
      expect(_ui(hubOk: false).hubControlsEnabled, isFalse);
      expect(
        _ui(hub: _hub(status: DeviceStatus.missing)).hubControlsEnabled,
        isFalse,
      );
      expect(
        _ui(hub: _hub(status: DeviceStatus.noPermission)).hubUnusable,
        isTrue,
      );
      expect(
        _ui(hubOk: false, hub: _hub(status: DeviceStatus.error)).hubUnusable,
        isTrue,
      );
    });

    test('are off when the hub is connected but cannot set the speed', () {
      expect(
        _ui(hub: _hub(capabilities: {DeviceCapability.fanSpeedRead}))
            .hubControlsEnabled,
        isFalse,
      );
    });
  });

  group('safe speed', () {
    test('is reported per group', () {
      final ui = _ui(
        hubOk: true,
        groups: const [
          FanGroupStatus(group: 1, duty: 75, failsafe: true),
          FanGroupStatus(group: 2, duty: 40, temp: 50),
        ],
      );
      expect(ui.groupFailsafe(1), isTrue);
      expect(ui.groupFailsafe(2), isFalse);
      expect(ui.groupFailsafe(3), isFalse);
      expect(ui.failsafe, isTrue);
      expect(
        _ui(hubOk: true, groups: const [], selectedGroup: 1).failsafe,
        isFalse,
      );
      expect(
        _ui(
          hubOk: true,
          groups: const [FanGroupStatus(group: 1, duty: 75, failsafe: true)],
          selectedGroup: 2,
        ).failsafe,
        isFalse,
      );
    });
  });

  group('readings', () {
    test('an invalid RPM is told apart from no reading', () {
      final ui = _ui(
        reading: {Metrics.alv2Rpm(2): 800},
        invalid: {Metrics.alv2Rpm(1)},
      );
      expect(ui.groupRpmInvalid(1), isTrue);
      expect(ui.groupRpmInvalid(2), isFalse);
      expect(ui.groupRpmInvalid(3), isFalse);
    });

    test('stale is carried through a selection', () {
      expect(_ui(stale: true).withSelectedGroup(2).stale, isTrue);
      expect(
        _ui(hub: _hub()).withSelectedGroup(2).hubDevice?.kind,
        DeviceKind.fans,
      );
    });
  });

  group('temperature sources', () {
    test('an unverified board offers no motherboard source', () {
      // Neutral ids of an unverified board are never a fan source.
      final ui = _ui(
        reading: {
          Metrics.cpuTctl: 50,
          for (final d in BoardSensorLayout.generic.temps) d.id: 40,
        },
      );
      expect(ui.sourceOptions.any((s) => s.isBoard), isFalse);
      expect(ui.sourceOptions, contains(FanTempSource.cpuTctl));
      expect(ui.sourceOptions, contains(FanTempSource.gpuEdge));
    });

    test('the selected source without a reading is offered and flagged', () {
      final config = FansConfig.defaults();
      final ui = _ui(
        config: config.replaced(
          config[1].copyWith(source: FanTempSource.boardVrm),
        ),
        reading: {Metrics.cpuTctl: 50},
        selectedGroup: 1,
      );
      expect(ui.sourceOptions, contains(FanTempSource.boardVrm));
      expect(ui.sourceHasNoReading(FanTempSource.boardVrm), isTrue);
      expect(ui.sourceFlagged(FanTempSource.boardVrm), isTrue);
      expect(ui.sourceFlagged(FanTempSource.cpuTctl), isFalse);
      expect(
        ui.sourceValueText(FanTempSource.boardVrm, AppStrings.en),
        'no reading',
      );
      expect(ui.sourceValueText(FanTempSource.cpuTctl, AppStrings.en), '50 °C');
    });

    test('an invalid source reading is named, not shown as a number', () {
      final ui = _ui(invalid: {Metrics.cpuTctl});
      expect(ui.sourceHasNoReading(FanTempSource.cpuTctl), isFalse);
      expect(ui.sourceFlagged(FanTempSource.cpuTctl), isTrue);
      expect(
        ui.sourceValueText(FanTempSource.cpuTctl, AppStrings.en),
        'invalid',
      );
    });
  });

  group('read-only fans', () {
    test('are empty when nothing was seen', () {
      expect(_ui().readOnlyFans, isEmpty);
    });

    test('the pump needs its verified-board metric, stopped is not absent', () {
      // A neutral header of an unverified board is never taken for the pump.
      final neutral = _ui(reading: {'board.fan1': 900}).readOnlyFans.single;
      expect(neutral.kind, ReadOnlyFanKind.header);
      final stopped = _ui(reading: {_pumpId: 0}).readOnlyFans.single;
      expect(stopped.kind, ReadOnlyFanKind.pump);
      expect(stopped.text(AppStrings.en, TemperatureUnit.celsius), 'stopped');
      expect(stopped.isFault, isTrue);
      final running = _ui(reading: {_pumpId: 2400}).readOnlyFans.single;
      expect(running.text(AppStrings.en, TemperatureUnit.celsius), '2,400 rpm');
      expect(running.isFault, isFalse);
    });

    test('a pump that stopped reporting says no reading', () {
      final fan = _ui(
        earlier: [
          {_pumpId: 2400},
        ],
      ).readOnlyFans.single;
      expect(fan.rpm, isNull);
      expect(fan.invalid, isFalse);
      expect(fan.text(AppStrings.en, TemperatureUnit.celsius), 'no reading');
    });

    test('an invalid reading is named', () {
      final fan = _ui(invalid: {_pumpId}).readOnlyFans.single;
      expect(fan.text(AppStrings.en, TemperatureUnit.celsius), 'invalid');
      expect(fan.isFault, isTrue);
    });

    test('motherboard headers appear once they turned', () {
      final ui = _ui(
        reading: {'board.fan.sys1': 0, 'board.fan.sys2': 0, _pumpId: 2000},
        earlier: [
          {'board.fan.sys1': 700},
        ],
      );
      expect(
        [for (final f in ui.readOnlyFans) f.metricId],
        [_pumpId, 'board.fan.sys1'],
      );
      expect(ui.readOnlyFans.last.kind, ReadOnlyFanKind.header);
    });

    test('the GPU fan follows its zero-fan state', () {
      GpuFanState state(Map<String, double> reading) =>
          _ui(reading: reading).readOnlyFans.single.gpuState;
      expect(state({Metrics.gpuFan: 900}), GpuFanState.spinning);
      expect(
        state({Metrics.gpuFan: 0, Metrics.gpuJunction: 40}),
        GpuFanState.zeroFan,
      );
      expect(
        state({Metrics.gpuFan: 0, Metrics.gpuJunction: 90}),
        GpuFanState.stoppedHot,
      );
      final zero = _ui(reading: {Metrics.gpuFan: 0, Metrics.gpuJunction: 40})
          .readOnlyFans
          .single;
      expect(
        zero.text(AppStrings.en, TemperatureUnit.celsius),
        AppStrings.en.monitoring.fanStoppedZeroFan,
      );
      expect(zero.isFault, isFalse);
      final hot = _ui(reading: {Metrics.gpuFan: 0, Metrics.gpuJunction: 90})
          .readOnlyFans
          .single;
      expect(hot.isFault, isTrue);
      expect(
        hot.text(AppStrings.en, TemperatureUnit.celsius),
        AppStrings.en.monitoring.fanStoppedHot,
      );
    });

    test('lists the pump, headers and GPU fan in that order', () {
      final ui = _ui(
        reading: {_pumpId: 2000, 'board.fan.sys1': 700, Metrics.gpuFan: 800},
      );
      expect(
        [for (final f in ui.readOnlyFans) f.kind],
        [ReadOnlyFanKind.pump, ReadOnlyFanKind.header, ReadOnlyFanKind.gpu],
      );
    });
  });
}
