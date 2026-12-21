import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../../core/ui/status_pill.dart';
import '../../domain/device.dart';
import '../../domain/device_info.dart';
import '../device_status_ui.dart';

class DeviceRow extends StatelessWidget {
  const DeviceRow(this.device, {super.key, this.lost = false});
  final DeviceInfo device;

  /// The device disappeared during this session.
  final bool lost;

  @override
  Widget build(BuildContext context) {
    final d = device;
    final strings = context.strings;
    final issue = deviceIssue(d, strings);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit * 1.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_icon(d.kind), color: context.colors.muted, size: 22),
          const SizedBox(width: WeSizes.unit * 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deviceName(d, strings),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: WeSizes.tight),
                Text(
                  d.model,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.colors.muted),
                ),
                if (d.detail != null)
                  SelectableText(
                    d.detail!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.colors.muted,
                      fontFamily: 'monospace',
                    ),
                  ),
                if (issue != null && d.status != DeviceStatus.ok)
                  Padding(
                    padding: const EdgeInsets.only(top: WeSizes.unit / 2),
                    child: Text(
                      issue,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: d.status.color(context.colors, lost: lost),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: WeSizes.unit * 2),
          StatusPill(
            label: d.status.label(strings, lost: lost),
            color: d.status.color(context.colors, lost: lost),
          ),
        ],
      ),
    );
  }

  static IconData _icon(DeviceKind kind) => switch (kind) {
    DeviceKind.fans => Icons.toys_outlined,
    DeviceKind.motherboard => Icons.developer_board_outlined,
    DeviceKind.memory => Icons.memory_outlined,
    DeviceKind.gpu => Icons.videogame_asset_outlined,
  };
}
