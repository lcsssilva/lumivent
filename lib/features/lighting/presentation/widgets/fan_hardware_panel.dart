// Right column (hardware mode): firmware mode panel for AL V2 fan groups.

import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../domain/hardware_mode/fan_hardware_mode.dart';
import '../../domain/hardware_mode/fan_mode_name.dart';
import '../../domain/canvas/led_layout.dart';
import '../../domain/light_device.dart';
import '../../domain/config/lighting_config.dart';
import '../../domain/hardware_mode/alv2_hardware_config.dart';
import '../lighting_labels.dart';
import 'panel_slider.dart';
import 'panel_row.dart';
import 'panel_dropdown.dart';
import 'color_swatch_button.dart';
import '../../../../core/ui/we_sizes.dart';

class FanHardwarePanel extends StatelessWidget {
  const FanHardwarePanel({
    super.key,
    required this.id,
    required this.config,
    required this.fanGroupNames,
    required this.modes,
    required this.onEdit,
    required this.onIdentify,
  });

  final LightDeviceId id;
  final LightingConfig config;

  /// Names of the hub groups 0–3.
  final List<String> fanGroupNames;

  /// Firmware modes the hub offers.
  final List<FanHardwareMode> modes;
  final ValueChanged<LightingConfigEdit> onEdit;

  /// Pings a hub group (0–3).
  final ValueChanged<int> onIdentify;

  @override
  Widget build(BuildContext context) {
    final group = id.hubGroup!;
    final cfg = config;
    final hw = cfg.alv2Hardware[group];
    final qty = cfg.fanQuantity[group];
    final mode = modes.byName(hw.mode);
    final groupNames = fanGroupNames;
    final order = cfg.alv2MergeOrder;
    final strings = context.strings;
    final l = strings.lighting;

    void setHw(Alv2HardwareConfig Function(Alv2HardwareConfig) f) =>
        onEdit((c) => c.withAlv2Hardware(group, f));

    // The config stores the base name (`Runway`); the `_Merge` variant is only
    // mapped here.
    final mergeBases = modes.mergeBases;
    final mergeBase = normalizeMergeBase(cfg.alv2MergeMode, mergeBases);
    final mergeMode = modes.byName(fanModeName(mergeBase, FanModeSuffix.merge));
    final merge = cfg.alv2MergeHardware;
    void setMerge(Alv2HardwareConfig Function(Alv2HardwareConfig) f) =>
        onEdit((c) => c.withMergeHardware(f));
    // Positions of the merge order that hold a port with fans; the empty
    // ports keep their positions (the merge skips them).
    final path = [
      for (final (i, g) in order.indexed)
        if (cfg.alv2Ports.contains(g)) i,
    ];

    final names = modes.namesOf(
      hw.scope == Alv2Scope.whole ? null : FanModeSuffix.inner,
    );
    return WeCard(
      flat: true,
      title: l.hardwareTitle(deviceLabel(strings, id, groupNames)),
      trailing: OutlinedButton(
        key: const ValueKey('identify'),
        onPressed: () => onIdentify(group),
        child: Text(l.identify),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<Alv2Scope>(
            key: const ValueKey('hw-scope'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: Alv2Scope.whole,
                label: Text(
                  l.wholeFan,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              ButtonSegment(
                value: Alv2Scope.innerOuter,
                label: Text(
                  l.innerOuter,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
            selected: {hw.scope},
            onSelectionChanged: (s) => setHw(
              (h) => h.copyWith(
                scope: s.first,
                mode: convertFanModeScope(
                  h.mode,
                  s.first,
                  isKnown: (n) => modes.byName(n) != null,
                ),
              ),
            ),
          ),
          const SizedBox(height: WeSizes.unit),
          PanelRow(
            label: l.mode,
            control: PanelDropdown<String>(
              key: const ValueKey('hw-mode'),
              value: hw.mode,
              items: names,
              labelOf: firmwareModeLabel,
              onChanged: (m) => setHw((h) => h.copyWith(mode: m)),
            ),
          ),
          if (cfg.alv2Merge)
            Padding(
              padding: const EdgeInsets.only(bottom: WeSizes.unit / 2),
              child: Text(
                l.mergeActive,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.colors.warn),
              ),
            ),
          ..._effectControls(strings, mode, hw, setHw, 'hw'),
          const Divider(height: 24),
          PanelRow(
            label: l.fansInGroup,
            control: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: const ValueKey('fan-qty-minus'),
                  tooltip: strings.lighting.fewerFans,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.remove),
                  onPressed: qty > 0
                      ? () => onEdit((c) => c.withFanQuantity(group, qty - 1))
                      : null,
                ),
                Text('$qty', key: const ValueKey('fan-qty')),
                IconButton(
                  key: const ValueKey('fan-qty-plus'),
                  tooltip: strings.lighting.moreFans,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.add),
                  onPressed: qty < maxFansPerGroup
                      ? () => onEdit((c) => c.withFanQuantity(group, qty + 1))
                      : null,
                ),
              ],
            ),
          ),
          PanelRow(
            label: l.mergeBetweenGroups,
            control: Switch(
              key: const ValueKey('hw-merge'),
              value: cfg.alv2Merge,
              onChanged: (v) => onEdit((c) => c.copyWith(alv2Merge: v)),
            ),
          ),
          if (cfg.alv2Merge) ...[
            PanelRow(
              label: l.mergeMode,
              control: PanelDropdown<String>(
                key: const ValueKey('hw-merge-mode'),
                value: mergeBase,
                items: mergeBases,
                labelOf: firmwareModeLabel,
                onChanged: (m) => onEdit((c) => c.copyWith(alv2MergeMode: m)),
              ),
            ),
            // The groups with fans, in the path the merge should take,
            // whatever port each chain is on.
            PanelRow(
              label: l.mergeOrder,
              control: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (n, i) in path.indexed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${n + 1}. '
                          '${fanGroupName(strings, order[i], groupNames)}',
                          key: ValueKey('merge-order-${n + 1}'),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        IconButton(
                          key: ValueKey('merge-up-${n + 1}'),
                          visualDensity: VisualDensity.compact,
                          tooltip: strings.common.before,
                          icon: const Icon(
                            Icons.arrow_upward,
                            size: WeSizes.iconMedium,
                          ),
                          onPressed: n > 0
                              ? () => onEdit(
                                  (c) =>
                                      c.withMergeOrderSwapped(i, path[n - 1]),
                                )
                              : null,
                        ),
                        IconButton(
                          key: ValueKey('merge-down-${n + 1}'),
                          visualDensity: VisualDensity.compact,
                          tooltip: strings.common.after,
                          icon: const Icon(
                            Icons.arrow_downward,
                            size: WeSizes.iconMedium,
                          ),
                          onPressed: n < path.length - 1
                              ? () => onEdit(
                                  (c) =>
                                      c.withMergeOrderSwapped(i, path[n + 1]),
                                )
                              : null,
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: WeSizes.unit / 2),
              child: Text(
                l.mergeShared,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.colors.warn),
              ),
            ),
            ..._effectControls(strings, mergeMode, merge, setMerge, 'merge'),
          ],
        ],
      ),
    );
  }

  /// Speed, brightness, direction and colors of one hardware effect. `prefix`
  /// namespaces the widget keys (group panel vs merge).
  List<Widget> _effectControls(
    AppStrings strings,
    FanHardwareMode? mode,
    Alv2HardwareConfig hw,
    void Function(Alv2HardwareConfig Function(Alv2HardwareConfig)) setHw,
    String prefix,
  ) {
    final l = strings.lighting;
    final colorCount = mode?.colorCount ?? 0;
    final colors = [for (var i = 0; i < colorCount; i++) hw.colorAt(i)];
    return [
      if (mode?.hasSpeed ?? false)
        PanelSlider(
          label: l.speed,
          valueText: '${hw.speed + 1}/5',
          value: hw.speed.toDouble(),
          min: 0,
          max: 4,
          divisions: 4,
          onChanged: (v) => setHw((h) => h.copyWith(speed: v.round())),
        ),
      PanelSlider(
        label: l.brightness,
        valueText: '${hw.brightness + 1}/5',
        value: hw.brightness.toDouble(),
        min: 0,
        max: 4,
        divisions: 4,
        onChanged: (v) => setHw((h) => h.copyWith(brightness: v.round())),
      ),
      if (mode?.hasDirection ?? false)
        PanelRow(
          label: l.direction,
          control: SegmentedButton<bool>(
            key: ValueKey('$prefix-direction'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, label: Text(l.right)),
              ButtonSegment(value: true, label: Text(l.left)),
            ],
            selected: {hw.directionLeft},
            onSelectionChanged: (s) =>
                setHw((h) => h.copyWith(directionLeft: s.first)),
          ),
        ),
      if (colorCount > 0)
        PanelRow(
          label: l.colors,
          control: Wrap(
            spacing: 6,
            children: [
              for (var i = 0; i < colors.length; i++)
                ColorSwatchButton(
                  key: ValueKey('$prefix-color-$i'),
                  color: colors[i],
                  size: 24,
                  onChanged: (c) => setHw((h) {
                    final next = [...colors];
                    next[i] = c;
                    return h.copyWith(colors: next);
                  }),
                ),
            ],
          ),
        ),
    ];
  }
}
