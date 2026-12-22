// Lighting module domain (pure Dart): lighting configuration.
//
// These are plain immutable value objects. The tolerant JSON codec (missing,
// unknown, or wrongly typed keys fall back per field, and the old
// `{"argbOff": true}` configuration remains valid) lives in
// `infrastructure/lighting_codec.dart`.

import 'package:freezed_annotation/freezed_annotation.dart';

import '../light_device.dart';
import '../native_effects/native_effects.dart';
import '../effects/effect_values.dart';
import '../rgb.dart';
import 'board_zone_config.dart';
import 'device_light_config.dart';
import '../hardware_mode/alv2_hardware_config.dart';
import '../hardware_mode/gpu_hardware_config.dart';

part 'lighting_config.freezed.dart';

const _defaultFanQuantity = [0, 3, 3, 1];
const _defaultAlv2Ports = [1, 2, 3];
const _defaultMergeOrder = [0, 1, 2, 3];
const _defaultAlv2Hardware = <Alv2HardwareConfig>[
  Alv2HardwareConfig(),
  Alv2HardwareConfig(),
  Alv2HardwareConfig(),
  Alv2HardwareConfig(),
];
const _defaultBoardZones = <int, BoardZoneConfig>{
  0x20: BoardZoneConfig(),
  0x22: BoardZoneConfig(),
  0x23: BoardZoneConfig(),
};
const _defaultGpuHardware = GpuHardwareConfig();

// ── AL V2 fans (firmware hardware modes) ────────────────────────────

/// Firmware mode scope: whole fan or inner + outer rings.
enum Alv2Scope { whole, innerOuter }

extension Alv2HardwareColors on Alv2HardwareConfig {
  /// Color slot [index] of the mode; slots the config does not hold yet come
  /// from the factory defaults, cycling when the mode has more colors.
  Rgb colorAt(int index) => index < colors.length
      ? colors[index]
      : Alv2HardwareConfig.defaultColors[index %
            Alv2HardwareConfig.defaultColors.length];
}

// ── Motherboard (ITE hardware effects) ─────────────────────────────────────

/// Addressable motherboard zones: IO Shield 1, LED_CPU, and IO Shield 2
/// (ITE §1.2).
const boardZoneIds = [0x20, 0x22, 0x23];

enum BoardEffectMode { static, pulse, flash, doubleFlash, colorCycle, wave }

// ── GPU (Gigabyte RX 9060 XT) ──────────────────────────────────────────────

/// Firmware effects of the GPU controller, in the order the UI shows them.
///
/// The byte codes belong to the devices module (`GpuEffectCode`); this enum
/// only carries the name the config persists. [colors] is the palette size
/// (only `ColorShift` uses one).
enum GpuEffect {
  off('Off'),
  staticColor('Static'),
  pulse('Pulse'),
  flash('Flash'),
  doubleFlash('DFlash'),
  cycle('Cycle'),
  wave('Wave'),
  gradient('Gradient'),
  colorShift('ColorShift', colors: 8),
  rainbow('Rainbow'),
  tricolor('Tricolor'),
  claws('Claws'),
  dazzle('Dazzle');

  const GpuEffect(this.styleName, {this.colors = 0});

  /// Effect name, as shown to the user.
  final String styleName;
  final int colors;

  /// Whether the firmware uses the speed byte for this effect.
  bool get hasSpeed => this != off && this != staticColor;

  /// Whether the firmware uses the brightness byte for this effect.
  bool get hasBrightness => this != off;
}

// ── General config ────────────────────────────────────────────────────────────

@Freezed(copyWith: false)
abstract class LightingConfig with _$LightingConfig {
  /// Generated constructor used by `copyWith`; the public factory below
  /// normalizes collections and fills per-device defaults.
  const factory LightingConfig.raw({
    @Default(false) bool argbOff,
    @Default(1) double brightness,
    @Default(true) bool offOnSleep,
    @Default(true) bool autoHardware,
    @Default(defaultEffectId) String effectId,
    @Default(<String, Map<String, Object?>>{})
    Map<String, Map<String, Object?>> effectValues,
    @Default(<LightDeviceId, DeviceLightConfig>{})
    Map<LightDeviceId, DeviceLightConfig> devices,
    @Default(_defaultFanQuantity) List<int> fanQuantity,
    @Default(_defaultAlv2Ports) List<int> alv2Ports,
    @Default(_defaultAlv2Hardware) List<Alv2HardwareConfig> alv2Hardware,
    @Default(false) bool alv2Merge,
    @Default('Runway') String alv2MergeMode,
    @Default(Alv2HardwareConfig()) Alv2HardwareConfig alv2MergeHardware,
    @Default(_defaultMergeOrder) List<int> alv2MergeOrder,
    @Default(_defaultBoardZones) Map<int, BoardZoneConfig> boardZones,
    @Default(_defaultGpuHardware) GpuHardwareConfig gpuHardware,
  }) = _LightingConfig;

  factory LightingConfig({
    bool argbOff = false,
    double brightness = 1,
    bool offOnSleep = true,
    bool autoHardware = true,
    String effectId = defaultEffectId,
    Map<String, Map<String, Object?>> effectValues = const {},
    Map<LightDeviceId, DeviceLightConfig> devices = const {},
    List<int> fanQuantity = defaultFanQuantity,
    List<int> alv2Ports = defaultAlv2Ports,
    List<Alv2HardwareConfig>? alv2Hardware,
    bool alv2Merge = false,
    String alv2MergeMode = 'Runway',
    Alv2HardwareConfig alv2MergeHardware = const Alv2HardwareConfig(),
    List<int> alv2MergeOrder = defaultMergeOrder,
    Map<int, BoardZoneConfig> boardZones = const {},
    GpuHardwareConfig gpuHardware = const GpuHardwareConfig(),
  }) {
    assert(fanQuantity.length == fanGroupSlots);
    assert(alv2Ports.every((g) => g >= 0 && g < fanGroupSlots));
    assert(isMergeOrder(alv2MergeOrder));
    assert(alv2Hardware == null || alv2Hardware.length == fanGroupSlots);
    return LightingConfig.raw(
      argbOff: argbOff,
      brightness: brightness,
      offOnSleep: offOnSleep,
      autoHardware: autoHardware,
      effectId: effectId,
      effectValues: Map.unmodifiable({
        for (final entry in effectValues.entries)
          entry.key: Map<String, Object?>.unmodifiable(entry.value),
      }),
      devices: Map.unmodifiable({
        for (final id in LightDeviceId.values)
          id: devices[id] ?? DeviceLightConfig.defaults(id),
      }),
      fanQuantity: List.unmodifiable(fanQuantity),
      alv2Ports: List.unmodifiable({...alv2Ports}.toList()..sort()),
      alv2Hardware: List.unmodifiable(alv2Hardware ?? _defaultAlv2Hardware),
      alv2Merge: alv2Merge,
      alv2MergeMode: alv2MergeMode,
      alv2MergeHardware: alv2MergeHardware,
      alv2MergeOrder: List.unmodifiable(alv2MergeOrder),
      boardZones: Map.unmodifiable({
        for (final zone in boardZoneIds)
          zone: boardZones[zone] ?? const BoardZoneConfig(),
      }),
      gpuHardware: gpuHardware,
    );
  }

  /// Hub groups (0–3).
  static const fanGroupSlots = 4;

  /// This machine since 2026-10-20: bottom 3 (G1), top 3 (G2), rear 1 (G3).
  static const defaultFanQuantity = _defaultFanQuantity;

  /// Ports assumed to have fans before the tachometers report (the layout
  /// above, with port 0 empty).
  static const defaultAlv2Ports = _defaultAlv2Ports;

  /// Fans given to a port found with fans and no settings of its own (the
  /// vendor software's default).
  static const newPortFans = 3;

  /// Hub default: the merge crosses the groups as numbered.
  static const defaultMergeOrder = _defaultMergeOrder;

  /// Whether [order] is a valid merge order: the 4 groups, each once.
  static bool isMergeOrder(List<Object?> order) =>
      order.length == fanGroupSlots &&
      {...order}.length == fanGroupSlots &&
      order.every((g) => g is int && g >= 0 && g < fanGroupSlots);
}

/// A user edit of the lighting configuration, applied to the current config.
typedef LightingConfigEdit = LightingConfig Function(LightingConfig current);

extension LightingConfigX on LightingConfig {
  /// Copies the config and re-applies the constructor normalization (complete
  /// device/zone maps and unmodifiable collections), like the former manual
  /// `copyWith` did.
  LightingConfig copyWith({
    bool? argbOff,
    double? brightness,
    bool? offOnSleep,
    bool? autoHardware,
    String? effectId,
    Map<String, Map<String, Object?>>? effectValues,
    Map<LightDeviceId, DeviceLightConfig>? devices,
    List<int>? fanQuantity,
    List<int>? alv2Ports,
    List<Alv2HardwareConfig>? alv2Hardware,
    bool? alv2Merge,
    String? alv2MergeMode,
    Alv2HardwareConfig? alv2MergeHardware,
    List<int>? alv2MergeOrder,
    Map<int, BoardZoneConfig>? boardZones,
    GpuHardwareConfig? gpuHardware,
  }) => LightingConfig(
    argbOff: argbOff ?? this.argbOff,
    brightness: brightness ?? this.brightness,
    offOnSleep: offOnSleep ?? this.offOnSleep,
    autoHardware: autoHardware ?? this.autoHardware,
    effectId: effectId ?? this.effectId,
    effectValues: effectValues ?? this.effectValues,
    devices: devices ?? this.devices,
    fanQuantity: fanQuantity ?? this.fanQuantity,
    alv2Ports: alv2Ports ?? this.alv2Ports,
    alv2Hardware: alv2Hardware ?? this.alv2Hardware,
    alv2Merge: alv2Merge ?? this.alv2Merge,
    alv2MergeMode: alv2MergeMode ?? this.alv2MergeMode,
    alv2MergeHardware: alv2MergeHardware ?? this.alv2MergeHardware,
    alv2MergeOrder: alv2MergeOrder ?? this.alv2MergeOrder,
    boardZones: boardZones ?? this.boardZones,
    gpuHardware: gpuHardware ?? this.gpuHardware,
  );

  DeviceLightConfig device(LightDeviceId id) =>
      devices[id] ?? DeviceLightConfig.defaults(id);

  /// Whether [id] is a fan group on a hub port with fans.
  bool hasFans(LightDeviceId id) => id.isFan && alv2Ports.contains(id.hubGroup);

  /// Fans of the group of [id]: 0 outside fans and on ports without fans.
  int fansOf(LightDeviceId id) => hasFans(id) ? fanQuantity[id.hubGroup!] : 0;

  /// Fans per hub port as the hardware must hold them: ports without fans
  /// get 0, so a merge skips them.
  List<int> get portFans => [
    for (final (g, q) in fanQuantity.indexed) alv2Ports.contains(g) ? q : 0,
  ];

  /// Validated values of effect [id] (or of the current effect).
  EffectValues? effectValuesFor([String? id]) {
    final e = nativeEffectById(id ?? effectId);
    return e?.valuesFrom(effectValues[e.id] ?? const {});
  }

  LightingConfig withDevice(LightDeviceId id, DeviceLightConfig cfg) =>
      copyWith(devices: {...devices, id: cfg});

  LightingConfig withEffectValue(String effect, String key, Object value) =>
      copyWith(
        effectValues: {
          ...effectValues,
          effect: {...?effectValues[effect], key: value},
        },
      );

  /// Replaces the hardware effect of hub group [group].
  LightingConfig withAlv2Hardware(
    int group,
    Alv2HardwareConfig Function(Alv2HardwareConfig current) change,
  ) => copyWith(
    alv2Hardware: [
      for (final (i, hw) in alv2Hardware.indexed) i == group ? change(hw) : hw,
    ],
  );

  /// Replaces the effect of the merge across the groups.
  LightingConfig withMergeHardware(
    Alv2HardwareConfig Function(Alv2HardwareConfig current) change,
  ) => copyWith(alv2MergeHardware: change(alv2MergeHardware));

  /// Hub [port] has fans now. A port without a fan count of its own gets
  /// [LightingConfig.newPortFans].
  LightingConfig withFanPortAdded(int port) {
    if (alv2Ports.contains(port)) return this;
    final added = copyWith(alv2Ports: [...alv2Ports, port]);
    return fanQuantity[port] > 0
        ? added
        : added.withFanQuantity(port, LightingConfig.newPortFans);
  }

  /// The fans of hub port [from] were moved to port [to]: the two ports swap
  /// their settings (device, fan count, hardware effect and place in the
  /// merge order), and [to] has fans instead of [from].
  LightingConfig withFanPortMoved(int from, int to) {
    if (from == to) return this;
    List<T> swapped<T>(List<T> list) => [
      for (final (i, v) in list.indexed)
        i == from
            ? list[to]
            : i == to
            ? list[from]
            : v,
    ];
    final a = LightDeviceId.forHubGroup(from)!;
    final b = LightDeviceId.forHubGroup(to)!;
    return copyWith(
      devices: {...devices, a: device(b), b: device(a)},
      fanQuantity: swapped(fanQuantity),
      alv2Ports: [
        for (final g in alv2Ports)
          if (g != from) g,
        to,
      ],
      alv2Hardware: swapped(alv2Hardware),
      alv2MergeOrder: [
        for (final g in alv2MergeOrder)
          g == from
              ? to
              : g == to
              ? from
              : g,
      ],
    );
  }

  /// Takes the behavior of [other] (what the lights do: effect and its values,
  /// brightness, hardware modes, per-device mode, color and on/off, ARGB and
  /// sleep switches) and keeps what describes this installation: fans per
  /// port, ports with fans, the merge order, and where each device sits on the
  /// canvas. Used to apply a saved profile.
  LightingConfig withBehaviorOf(LightingConfig other) => other.copyWith(
    fanQuantity: fanQuantity,
    alv2Ports: alv2Ports,
    alv2MergeOrder: alv2MergeOrder,
    devices: {
      for (final id in LightDeviceId.values)
        id: other.device(id).copyWith(placement: device(id).placement),
    },
  );

  /// Whether applying [other] would change nothing: the behavior equals,
  /// whatever the installation fields hold.
  bool hasBehaviorOf(LightingConfig other) => withBehaviorOf(other) == this;

  /// Sets how many fans hub [group] has.
  LightingConfig withFanQuantity(int group, int quantity) => copyWith(
    fanQuantity: [
      for (final (i, q) in fanQuantity.indexed) i == group ? quantity : q,
    ],
  );

  /// Swaps positions [from] and [to] of the merge order.
  LightingConfig withMergeOrderSwapped(int from, int to) {
    final order = [...alv2MergeOrder];
    final moved = order[from];
    order[from] = order[to];
    order[to] = moved;
    return copyWith(alv2MergeOrder: order);
  }

  /// Replaces the hardware effect of motherboard zone [zone].
  LightingConfig withBoardZone(
    int zone,
    BoardZoneConfig Function(BoardZoneConfig current) change,
  ) => copyWith(boardZones: {...boardZones, zone: change(boardZones[zone]!)});

  /// Replaces the GPU hardware effect.
  LightingConfig withGpuHardware(
    GpuHardwareConfig Function(GpuHardwareConfig current) change,
  ) => copyWith(gpuHardware: change(gpuHardware));
}
