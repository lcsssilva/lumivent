import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/no_reading.dart';
import '../../../../core/ui/status_tone.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../devices/devices.dart' show DeviceStatusUi, deviceIssue;
import '../../domain/fan_group.dart';
import '../fans_labels.dart';
import '../view_models/fans_ui_state.dart';
import '../view_models/fans_view_model.dart';
import '../widgets/fan_group_header.dart';
import '../widgets/fan_group_options_card.dart';
import '../widgets/fan_group_tile.dart';
import '../widgets/fan_notice.dart';
import '../widgets/fan_read_only_section.dart';
import '../widgets/fan_speed_curve_card.dart';

/// AL V2 fan speed: groups, presets, options, and curve editor.
class FansView extends ConsumerWidget {
  const FansView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(fansViewModelProvider);
    final viewModel = ref.read(fansViewModelProvider.notifier);
    final strings = context.strings;
    final enabled = ui.hubControlsEnabled;

    void applyToAll() {
      viewModel.applyCurveToAll();
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            strings.fans.appliedToAll(fanGroupLabel(strings, ui.group)),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(WeSizes.unit * 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ui.hubUnusable) ...[
            FanNotice(
              key: const ValueKey('hub-banner'),
              icon: ui.hubBannerTone.icon,
              color: ui.hubBannerTone.color(context.colors),
              message: strings.fans.hubBanner(_hubStatusText(strings, ui)),
            ),
            const SizedBox(height: WeSizes.unit * 2),
          ],
          if (ui.stale) ...[
            NoReading(strings.monitoring.staleReadings),
            const SizedBox(height: WeSizes.unit),
          ],
          _groupsHeaderRow(
            context,
            strings,
            ui,
            onApplyAll: enabled ? applyToAll : null,
          ),
          const SizedBox(height: WeSizes.unit * 1.5),
          _groupTilesRow(
            context,
            strings,
            ui,
            onGroupTap: viewModel.selectGroup,
          ),
          const SizedBox(height: WeSizes.unit * 2),
          if (ui.failsafe) ...[
            FanNotice(
              key: const ValueKey('failsafe-notice'),
              icon: StatusTone.warn.icon,
              color: StatusTone.warn.color(context.colors),
              message: strings.fans.failsafeNotice,
            ),
            const SizedBox(height: WeSizes.unit * 2),
          ],
          WeCard(
            child: FanGroupHeader(
              key: ValueKey('header-${ui.selectedIndex}'),
              group: ui.group,
              rpm: ui.rpm,
              status: ui.groupStatus,
              hubOk: ui.hubOk,
              rpmInvalid: ui.rpmInvalid,
              stale: ui.stale,
              sizeEnabled: enabled,
              onName: viewModel.renameGroup,
              onSize: viewModel.setSize,
            ),
          ),
          const SizedBox(height: WeSizes.unit * 2),
          FanSpeedCurveCard(
            ui: ui,
            enabled: enabled,
            onPreset: viewModel.setPreset,
            onCurveChanged: viewModel.previewCurve,
            onCurveCommit: viewModel.commitCurve,
          ),
          const SizedBox(height: WeSizes.unit * 2),
          FanGroupOptionsCard(
            ui: ui,
            enabled: enabled,
            onStartStop: viewModel.setStartStop,
            onSource: viewModel.setSource,
            onResponse: viewModel.setResponse,
          ),
          const SizedBox(height: WeSizes.unit * 2),
          FanReadOnlySection(
            fans: ui.readOnlyFans,
            unit: ui.temperatureUnit,
            stale: ui.stale,
          ),
        ],
      ),
    );
  }

  /// Status of the hub and, when the last scan has one, what to do about it.
  String _hubStatusText(AppStrings strings, FansUiState ui) {
    final device = ui.hubDevice;
    if (device == null) return strings.fans.hubUnavailable;
    final issue = deviceIssue(device, strings);
    final status = device.status.label(strings, lost: ui.hubLost);
    return issue == null ? status : '$status. $issue';
  }

  /// Row with the groups title and the "apply to all" action.
  Widget _groupsHeaderRow(
    BuildContext context,
    AppStrings strings,
    FansUiState ui, {
    required VoidCallback? onApplyAll,
  }) {
    final f = strings.fans;
    final groupLabel = fanGroupLabel(strings, ui.group);
    return Row(
      children: [
        Expanded(
          child: Text(
            f.groupsTitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.colors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Tooltip(
          message: f.applyAllTooltip(groupLabel),
          child: FilledButton.tonalIcon(
            key: const ValueKey('opt-apply-all'),
            icon: const Icon(Icons.copy_all, size: WeSizes.iconMedium),
            label: Text(f.applyAllLabel(groupLabel)),
            onPressed: onApplyAll,
          ),
        ),
      ],
    );
  }

  /// Row with one tile per hub group.
  Widget _groupTilesRow(
    BuildContext context,
    AppStrings strings,
    FansUiState ui, {
    required ValueChanged<int> onGroupTap,
  }) {
    final present = ui.groupsWithFan;
    return Row(
      children: [
        for (var g = 0; g < fanGroupCount; g++) ...[
          if (g > 0) const SizedBox(width: WeSizes.unit * 2),
          Expanded(
            child: FanGroupTile(
              config: ui.config[g],
              rpm: ui.groupRpm(g),
              hasFan: present[g],
              selected: g == ui.selectedIndex,
              label: fanGroupLabel(strings, ui.config[g]),
              invalid: ui.groupRpmInvalid(g),
              failsafe: ui.groupFailsafe(g),
              stale: ui.stale,
              onTap: () => onGroupTap(g),
            ),
          ),
        ],
      ],
    );
  }
}
