import '../../../../core/i18n/app_strings.dart';
import '../../../../core/ui/status_tone.dart';
import '../../../devices/devices.dart' show DeviceCapability, DeviceInfo;
import '../../../monitoring/monitoring.dart';
import '../../../preferences/preferences.dart';
import '../../application/fan_group_status.dart';
import '../../application/fan_temp_metric.dart';
import '../../application/hub_port_presence.dart';
import '../../application/messages/fans_status.dart';
import '../../domain/fan_group.dart';
import '../../domain/fan_group_config.dart';
import '../../domain/fans_config.dart';
import 'read_only_fan_ui_state.dart';

/// Everything the fans view renders: the configuration, the live readings,
/// and the group the user selected. Derived values are computed from these
/// inputs so the view only formats and lays them out.
class FansUiState {
  const FansUiState({
    required this.config,
    required this.history,
    required this.status,
    required this.temperatureUnit,
    this.selectedGroup,
    this.hubDevice,
    this.hubLost = false,
    this.stale = false,
  });

  /// Samples kept for the live trace drawn over the curve.
  static const traceLength = 60;

  /// Minimum gap (°C) between the raw and the filtered temperature for the
  /// raw reading to be shown next to it.
  static const rawTemperatureGap = .5;

  final FansConfig config;
  final SensorHistory history;

  /// Last fan loop cycle (`null` until the first cycle).
  final FansStatus? status;
  final TemperatureUnit temperatureUnit;

  /// Group chosen by the user; `null` selects [selectedIndex] automatically.
  final int? selectedGroup;

  /// The AL V2 hub in the last device scan; `null` before the first scan.
  final DeviceInfo? hubDevice;

  /// The hub was connected earlier in this session and went away (see
  /// `lostDevicesProvider`), as opposed to never having been found.
  final bool hubLost;

  /// Sampling stopped: live readings are old, saved settings are not.
  final bool stale;

  FansUiState withSelectedGroup(int group) => FansUiState(
    config: config,
    history: history,
    status: status,
    temperatureUnit: temperatureUnit,
    selectedGroup: group,
    hubDevice: hubDevice,
    hubLost: hubLost,
    stale: stale,
  );

  /// Whether each hub group has ever reported a positive RPM.
  List<bool> get groupsWithFan => [
    for (var g = 0; g < fanGroupCount; g++) hubPortHasFan(history, g),
  ];

  /// The user's choice, else the first group with a fan, else group 1.
  int get selectedIndex {
    final explicit = selectedGroup;
    if (explicit != null) return explicit;
    final present = groupsWithFan;
    return present.contains(true) ? present.indexOf(true) : 1;
  }

  FanGroupConfig get group => config[selectedIndex];

  FanGroupStatus? get groupStatus => _statusOf(selectedIndex);

  /// `null` until the engine reports a cycle.
  bool? get hubOk => status?.hubOk;

  /// Whether the speed controls (curve, preset, options, fan size) can be
  /// used. They are on when the engine loop reports the hub answering, or the
  /// last scan says the hub can set fan speed (so an outdated scan never locks
  /// a working hub), and while neither is known yet. They are off only when
  /// the hub is known to be unusable. Group name is a plain setting that
  /// never reaches the hub, so it does not depend on this.
  bool get hubControlsEnabled {
    final device = hubDevice;
    if (status?.hubOk == true) return true;
    if (device != null && device.supports(DeviceCapability.fanControl)) {
      return true;
    }
    return status?.hubOk == null && device == null;
  }

  /// The hub is known to be unusable: show why and disable the controls.
  bool get hubUnusable => !hubControlsEnabled;

  /// Tone of the unusable-hub banner: a lost hub is disconnected, any other
  /// problem is a warning.
  StatusTone get hubBannerTone =>
      hubLost ? StatusTone.disconnected : StatusTone.warn;

  FanGroupStatus? _statusOf(int group) =>
      status?.groups.where((g) => g.group == group).firstOrNull;

  /// The group runs at the safe speed because its temperature source stopped.
  bool groupFailsafe(int group) => _statusOf(group)?.failsafe ?? false;

  bool get failsafe => groupFailsafe(selectedIndex);

  SensorSample? get latest => history.latest;

  /// Whether the latest sample flagged [metric] as implausible.
  bool isInvalid(String metric) => latest?.isInvalid(metric) ?? false;

  bool groupRpmInvalid(int group) => isInvalid(Metrics.alv2Rpm(group));

  bool get rpmInvalid => groupRpmInvalid(selectedIndex);

  double? groupRpm(int group) => latest?[Metrics.alv2Rpm(group)];

  double? get rpm => groupRpm(selectedIndex);

  double? get _sourceReading => latest?[fanTempMetric(group.source)];

  /// Temperature driving the curve: the engine's filtered value, else the
  /// current reading of the group's source.
  double? get temperature => groupStatus?.temp ?? _sourceReading;

  /// Unfiltered temperature of the group's source.
  double? get rawTemperature => groupStatus?.rawTemp ?? _sourceReading;

  /// Whether the raw reading differs enough from [temperature] to be shown.
  bool get showsRawTemperature {
    final temp = temperature, raw = rawTemperature;
    return temp != null &&
        raw != null &&
        (raw - temp).abs() >= rawTemperatureGap;
  }

  /// Last [traceLength] readings that have both the temperature and the RPM.
  List<({double temp, double rpm})> get trace {
    final tempMetric = fanTempMetric(group.source);
    final rpmMetric = Metrics.alv2Rpm(selectedIndex);
    final samples = history.samples;
    final recent = samples.length > traceLength
        ? samples.sublist(samples.length - traceLength)
        : samples;
    return [
      for (final s in recent)
        if (s[tempMetric] != null && s[rpmMetric] != null)
          (temp: s[tempMetric]!, rpm: s[rpmMetric]!),
    ];
  }

  /// Current reading of [source], `null` when the sensor is not reporting.
  double? sourceTemperature(FanTempSource source) =>
      latest?[fanTempMetric(source)];

  /// Whether [source] has neither a value nor an implausible one now.
  bool sourceHasNoReading(FanTempSource source) =>
      sourceTemperature(source) == null && !isInvalid(fanTempMetric(source));

  /// [source] has no usable reading: none now, or an implausible one.
  bool sourceFlagged(FanTempSource source) =>
      sourceHasNoReading(source) || isInvalid(fanTempMetric(source));

  /// Text beside [source] in the picker: its temperature, "invalid", or "no
  /// reading".
  String sourceValueText(FanTempSource source, AppStrings strings) =>
      isInvalid(fanTempMetric(source))
      ? strings.monitoring.invalidReading
      : sourceHasNoReading(source)
      ? strings.fans.noReading
      : formatTemp(sourceTemperature(source), temperatureUnit);

  /// Sources offered for the group: CPU/GPU always; a motherboard sensor only
  /// while it reports a value or when it is the selected source.
  List<FanTempSource> get sourceOptions => [
    for (final s in FanTempSource.values)
      if (!s.isBoard || s == group.source || sourceTemperature(s) != null) s,
  ];

  /// The pump, motherboard fan headers and GPU fan that were seen, which
  /// Lumivent only reads. The pump is on CPU_FAN of the verified board only
  /// (other boards use neutral ids), so it appears only when that metric was
  /// seen. Headers appear once they have turned, as in the hardware screen,
  /// because unused headers read 0 forever.
  List<ReadOnlyFanUiState> get readOnlyFans {
    final pumpId = Metrics.boardFans.first.id;
    ReadOnlyFanUiState entry(
      ReadOnlyFanKind kind,
      String id,
      String label, {
      GpuFanState gpu = GpuFanState.unknown,
    }) => ReadOnlyFanUiState(
      kind: kind,
      metricId: id,
      fallbackLabel: label,
      rpm: latest?[id],
      invalid: isInvalid(id),
      gpuState: gpu,
    );
    return [
      if (history.seen(pumpId))
        entry(ReadOnlyFanKind.pump, pumpId, Metrics.boardFans.first.label),
      for (final d in BoardSensorLayout.knownFans)
        if (d.id != pumpId && (history.everPositive(d.id) || isInvalid(d.id)))
          entry(ReadOnlyFanKind.header, d.id, d.label),
      if (history.seen(Metrics.gpuFan))
        entry(
          ReadOnlyFanKind.gpu,
          Metrics.gpuFan,
          'GPU fan',
          gpu: gpuFanState(
            rpm: latest?[Metrics.gpuFan],
            junction: latest?[Metrics.gpuJunction],
          ),
        ),
    ];
  }
}
