import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_pill.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../devices/devices.dart'
    show DeviceInfo, DeviceStatus, DeviceStatusUi, deviceIssue, deviceName;

/// One RGB or fan device of a component: name, model, status, and the issue
/// text when it is not connected.
class HardwareDeviceTile extends StatelessWidget {
  const HardwareDeviceTile(this.device, {super.key, this.lost = false});

  final DeviceInfo device;

  /// The device disappeared during this session.
  final bool lost;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final d = device;
    final issue = deviceIssue(d, strings);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deviceName(d, strings),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  d.model,
                  style: TextStyle(color: colors.muted, fontSize: 12.5),
                ),
                if (d.detail != null)
                  SelectableText(
                    d.detail!,
                    style: TextStyle(
                      color: colors.muted,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                if (issue != null && d.status != DeviceStatus.ok)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      issue,
                      style: TextStyle(
                        color: d.status.color(colors, lost: lost),
                        fontSize: 12.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: WeSizes.unit * 2),
          StatusPill(
            label: d.status.label(strings, lost: lost),
            color: d.status.color(colors, lost: lost),
          ),
        ],
      ),
    );
  }
}
