import 'dart:async';
import 'dart:io';

import '../../core/backend/command_result.dart';
import '../../core/backend/fan_group_telemetry.dart';
import '../../core/backend/fans_telemetry.dart';
import '../../core/backend/lighting_telemetry.dart';
import '../../core/backend/rgb_device_status.dart';
import '../../core/backend/telemetry_snapshot.dart';
import '../../core/backend/telemetry_trend.dart';
import '../../core/backend/telemetry_trend_bucket.dart';
import '../../core/backend/trend_metric_stats.dart';
import '../../core/engine/engine_api.dart';
import '../../core/engine/engine_command.dart';
import '../../core/engine/engine_event.dart';
import '../../core/engine/engine_stopped.dart';
import '../../core/engine/shutdown_engine.dart';
import '../../features/devices/devices.dart';
import '../../features/fans/fans.dart';
import '../../features/lighting/lighting.dart';
import '../../features/monitoring/monitoring.dart';
import 'devices_mapping.dart';
import 'fake_scenario.dart';
import 'fake_scenario_profile.dart';
import 'fake_telemetry_source.dart';
import 'fans_mapping.dart';
import 'lighting_mapping.dart';
import 'reading_mapping.dart';
import 'ssd_mapping.dart';
import 'trend_mapping.dart';

/// Simulated [EngineApi]: same commands and events as the isolate engine, with
/// deterministic data and no hardware access.
///
/// It is selected only by `LUMIVENT_BACKEND=fake`; nothing here runs in a
/// normal installation. Commands still produce a [CommandResult], so the
/// failure paths (refused RGB or fan writes, timeout) are exercised before the
/// Rust backend exists.
class FakeBackend implements EngineApi {
  FakeBackend(
    this.scenario, {
    this.period = const Duration(seconds: 1),
    this.deliveryDelay = const Duration(milliseconds: 300),
    this.gpuLossDelay,
    this.reconnectDelay,
  }) {
    _profile = FakeScenarioProfile.of(scenario);
    _source = FakeTelemetrySource(_profile);
    // The unavailable scenario still answers commands (with a timeout), so its
    // telemetry source is created but never published.
    if (!_silent) _configure(_profile);
  }

  /// The backend does not answer: no event is published and every command
  /// fails with a timeout.
  bool get _silent => scenario == FakeScenario.backendUnavailable;

  final FakeScenario scenario;
  final Duration period;

  /// How long a configuration command stays pending before the simulated
  /// devices report it as sent.
  final Duration deliveryDelay;

  /// Overrides the profile's delay before the GPU goes missing (tests use
  /// milliseconds).
  final Duration? gpuLossDelay;

  /// Overrides the profile's delay before a disconnected device comes back
  /// (tests use milliseconds).
  final Duration? reconnectDelay;
  final _events = StreamController<EngineEvent>.broadcast();
  final _last = <Type, EngineEvent>{};
  final commands = <EngineCommand>[];
  final results = <CommandResult>[];

  late FakeScenarioProfile _profile;
  late FakeTelemetrySource _source;
  Timer? _timer;
  Timer? _reconnect;
  Timer? _gpuLoss;
  Timer? _deliveryTimer;

  /// Whether the last configuration reached the devices; false between a
  /// configuration command and [deliveryDelay].
  var _delivered = true;
  var _tick = 0;
  var _rgbCommandFailed = false;
  var _fanCommandFailed = false;
  var _closed = false;
  Future<void>? _shutdownFuture;

  @override
  Stream<EngineEvent> get events => _events.stream;

  @override
  T? lastEvent<T extends EngineEvent>() => _last[T] as T?;

  void _configure(FakeScenarioProfile profile) {
    _timer?.cancel();
    _gpuLoss?.cancel();
    _profile = profile;
    _source = FakeTelemetrySource(profile);
    final now = DateTime.now();
    _emit(devicesChangedFrom(_source.devices(now)));
    _emit(ssdsUpdatedFrom(_source.ssds(now)));
    _emitSample(0, now);
    _emitStatuses();
    if (profile.telemetryRunning) {
      _timer = Timer.periodic(
        period,
        (_) => _emitSample(++_tick, DateTime.now()),
      );
    }
    final gpuLoss = profile.loseGpuAfter == null
        ? null
        : gpuLossDelay ?? profile.loseGpuAfter;
    if (gpuLoss != null) {
      _gpuLoss = Timer(gpuLoss, () => _configure(_profile.withoutGpu));
    }
    final reconnect = profile.reconnectAfter;
    if (reconnect != null) {
      _reconnect = Timer(reconnectDelay ?? reconnect, () {
        _emit(devicesChangedFrom(_source.devices(DateTime.now())));
        _configure(_profile.recovered);
      });
    }
  }

  void _emitSample(int tick, DateTime at) {
    final snapshot = TelemetrySnapshot(
      sequence: tick,
      capturedAt: at,
      readings: _source.readings(tick, at),
    );
    _emit(SensorsUpdated(sensorSampleFrom(snapshot)));
  }

  void _emitStatuses() {
    _emit(_lightingStatus());
    _emit(_fansStatus());
  }

  LightingStatus _lightingStatus() {
    RgbDeviceStatus status(LightDeviceId id) {
      final connected = switch (id) {
        _ when id.isFan => _profile.hubConnected,
        LightDeviceId.gpu => _profile.gpuConnected,
        _ => _profile.devicesConnected,
      };
      if (!connected) {
        final issue = switch (id) {
          _ when id.isFan => RgbOutputIssue.hub,
          LightDeviceId.gpu => RgbOutputIssue.gpu,
          LightDeviceId.chassis ||
          LightDeviceId.motherboard => RgbOutputIssue.ite,
          _ => RgbOutputIssue.ram,
        };
        return RgbDeviceStatus(
          device: id.name,
          state: RgbOutputState.unavailable,
          issue: issue,
        );
      }
      if (_rgbCommandFailed) {
        return RgbDeviceStatus(
          device: id.name,
          state: RgbOutputState.unavailable,
          issue: RgbOutputIssue.blocked,
          args: const ['simulated command failure'],
        );
      }
      return RgbDeviceStatus(
        device: id.name,
        state: RgbOutputState.ok,
        delivery: _delivered ? RgbDelivery.sent : RgbDelivery.pending,
      );
    }

    return lightingStatusFrom(
      LightingTelemetry(
        devices: [for (final id in LightDeviceId.values) status(id)],
        fps: _profile.telemetryRunning ? 30 : 0,
      ),
    );
  }

  /// The duty the fan loop sends when a group's temperature source is lost:
  /// the default group's own curve with no temperature.
  static final _failsafeDuty = FansConfig.defaults()[1].exitDuty(null);

  FansStatus _fansStatus() {
    if (!_profile.hubConnected) {
      return fansStatusFrom(const FansTelemetry(groups: [], hubOk: false));
    }
    // Unreadable sensors leave the group untouched, like the engine: no
    // temperature, no target, no duty. A refused write still means the hub is
    // connected and its motherboard sync was disabled at init.
    final readable = _profile.sensorsReadable;
    return fansStatusFrom(
      FansTelemetry(
        groups: [
          for (var group = 1; group < 4; group++)
            if (_profile.fanFailsafe && group == 1)
              // Source lost: the loop runs the safe duty with no temperature.
              FanGroupTelemetry(
                group: group,
                duty: _failsafeDuty,
                failsafe: true,
              )
            else
              FanGroupTelemetry(
                group: group,
                temperature: readable ? (52 + group).toDouble() : null,
                rawTemperature: readable ? (52 + group).toDouble() : null,
                targetRpm: readable
                    ? (_profile.fanStopped ? 0 : 1000 + group * 100)
                    : null,
                duty: !readable
                    ? null
                    : _profile.fanStopped
                    ? fanStopDuty
                    : 70 + group * 5,
              ),
        ],
        hubOk: !_fanCommandFailed,
        syncOff: true,
      ),
    );
  }

  @override
  void send(EngineCommand command) {
    if (_closed) return;
    commands.add(command);
    final result = _silent
        ? CommandResult.failure(
            _commandName(command),
            CommandError.timeout,
            message: 'simulated backend unavailable',
          )
        : _execute(command);
    results.add(result);
    if (!result.isOk) {
      stderr.writeln(
        'fake backend: ${result.command}: ${result.error}: '
        '${result.message ?? result.detail ?? ''}',
      );
    }
  }

  CommandResult _execute(EngineCommand command) => switch (command) {
    RequestSensorHistory() => _replayHistory(),
    RequestSensorTrend() => _replayTrend(),
    RescanDevices() => _rescan(),
    SetArgbOff(:final off) => _setArgb(off, command: 'setArgbOff'),
    SetLightingConfig(:final config) => _setArgb(
      config.argbOff,
      command: 'setLightingConfig',
    ),
    SetFansConfig() => _setFans(),
    SetLightingFps() => _lightingAccepted('setLightingFps'),
    SetHtmlEffectFrame() => _lightingAccepted('setHtmlEffectFrame'),
    IdentifyFanGroup() => _identifyFanGroup(),
    ShutdownEngine() => _shutdownFromCommand(),
    _ => CommandResult.failure(
      _commandName(command),
      CommandError.unsupported,
      message: 'command not handled by the simulated backend',
    ),
  };

  CommandResult _replayHistory() {
    final now = DateTime.now();
    final samples = [
      for (var i = 60; i > 0; i--)
        () {
          final at = now.subtract(Duration(seconds: i));
          return sensorSampleFrom(
            TelemetrySnapshot(
              sequence: 61 - i,
              capturedAt: at,
              readings: _source.readings(i, at),
            ),
          );
        }(),
    ];
    _emit(SensorHistoryReplay(samples));
    return const CommandResult.ok('requestSensorHistory');
  }

  /// One simulated hour reduced to 10 s buckets, built as a backend would send
  /// it (transport buckets) and mapped like the real trend. Each bucket reduces
  /// the simulated readings of its seconds; the telemetry source is the same
  /// one the live samples come from.
  CommandResult _replayTrend() {
    final now = DateTime.now();
    final width = SensorTrend.bucketWidth.inSeconds;
    final newest = SensorTrend.bucketStart(now);
    final buckets = <TelemetryTrendBucket>[];
    for (var i = SensorTrend.capacity; i >= 0; i--) {
      final start = newest.subtract(Duration(seconds: i * width));
      final stats = <String, TrendMetricStats>{};
      for (var s = 0; s < width; s++) {
        final at = start.add(Duration(seconds: s));
        // The newest bucket only holds the seconds that already happened.
        if (at.isAfter(now)) break;
        final tick = (SensorTrend.capacity - i) * width + s;
        final values = TelemetrySnapshot(
          sequence: tick,
          capturedAt: at,
          readings: _source.readings(tick, at),
        ).availableValues;
        for (final MapEntry(:key, :value) in values.entries) {
          final old = stats[key];
          stats[key] = TrendMetricStats(
            id: key,
            min: old == null || value < old.min ? value : old.min,
            max: old == null || value > old.max ? value : old.max,
            sum: (old?.sum ?? 0) + value,
            count: (old?.count ?? 0) + 1,
          );
        }
      }
      if (stats.isNotEmpty) {
        buckets.add(
          TelemetryTrendBucket(start: start, metrics: stats.values.toList()),
        );
      }
    }
    _emit(SensorTrendReplay(sensorTrendFrom(TelemetryTrend(buckets: buckets))));
    return const CommandResult.ok('requestSensorTrend');
  }

  /// Lighting commands need at least one controller; a refused write is
  /// reported separately by the per-device status.
  CommandResult _lightingAccepted(String command) {
    if (!_profile.devicesConnected) {
      return CommandResult.failure(
        command,
        CommandError.disconnected,
        message: 'simulated lighting controller disconnected',
      );
    }
    return CommandResult.ok(command);
  }

  CommandResult _identifyFanGroup() {
    if (!_profile.hubConnected) {
      return const CommandResult.failure(
        'identifyFanGroup',
        CommandError.disconnected,
        message: 'simulated hub disconnected',
      );
    }
    return const CommandResult.ok('identifyFanGroup');
  }

  CommandResult _rescan() {
    _emit(devicesChangedFrom(_source.devices(DateTime.now())));
    return const CommandResult.ok('rescanDevices');
  }

  CommandResult _setArgb(bool off, {required String command}) {
    if (!_profile.devicesConnected) {
      return CommandResult.failure(
        command,
        CommandError.disconnected,
        message: 'simulated lighting controller disconnected',
      );
    }
    if (_profile.rgbCommandsFail) {
      _rgbCommandFailed = true;
      _emitStatuses();
      return CommandResult.failure(
        command,
        CommandError.rejected,
        message: 'simulated controller refusal',
      );
    }
    _emit(ArgbStateChanged(off));
    _delivered = false;
    _emitStatuses();
    _deliveryTimer?.cancel();
    _deliveryTimer = Timer(deliveryDelay, () {
      _delivered = true;
      _emitStatuses();
    });
    return CommandResult.ok(command);
  }

  CommandResult _setFans() {
    if (!_profile.hubConnected) {
      return const CommandResult.failure(
        'setFansConfig',
        CommandError.disconnected,
        message: 'simulated hub disconnected',
      );
    }
    if (_profile.fanCommandsFail) {
      _fanCommandFailed = true;
      _emitStatuses();
      return const CommandResult.failure(
        'setFansConfig',
        CommandError.unavailable,
        message: 'simulated hub refusal',
      );
    }
    _fanCommandFailed = false;
    _emit(_fansStatus());
    return const CommandResult.ok('setFansConfig');
  }

  CommandResult _shutdownFromCommand() {
    unawaited(shutdown());
    return const CommandResult.ok('shutdownEngine');
  }

  String _commandName(EngineCommand command) => switch (command) {
    RequestSensorHistory() => 'requestSensorHistory',
    RequestSensorTrend() => 'requestSensorTrend',
    RescanDevices() => 'rescanDevices',
    SetArgbOff() => 'setArgbOff',
    SetLightingConfig() => 'setLightingConfig',
    SetFansConfig() => 'setFansConfig',
    SetLightingFps() => 'setLightingFps',
    SetHtmlEffectFrame() => 'setHtmlEffectFrame',
    IdentifyFanGroup() => 'identifyFanGroup',
    ShutdownEngine() => 'shutdownEngine',
    // A command added later still gets a usable name in the diagnostic.
    _ => command.runtimeType.toString(),
  };

  /// Records the event immediately and delivers it on a microtask, like the
  /// real engine, which answers through its port. Nothing is delivered during
  /// a provider build or reentrantly from `send`.
  void _emit(EngineEvent event) {
    if (_closed) return;
    _last[event.runtimeType] = event;
    scheduleMicrotask(() {
      if (!_closed) _events.add(event);
    });
  }

  @override
  Future<void> shutdown() => _shutdownFuture ??= _shutdown();

  Future<void> _shutdown() async {
    _timer?.cancel();
    _reconnect?.cancel();
    _gpuLoss?.cancel();
    _deliveryTimer?.cancel();
    // Let events already scheduled reach their listeners before the stream
    // closes; the stop event goes out after them.
    await Future<void>.microtask(() {});
    _closed = true;
    _last[EngineStopped] = const EngineStopped();
    _events.add(const EngineStopped());
    await _events.close();
  }
}
