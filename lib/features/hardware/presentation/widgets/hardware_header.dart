import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';
import '../hardware_labels.dart';
import '../view_models/hardware_component_ui_state.dart';
import 'hardware_capability_chips.dart';
import 'hardware_device_tile.dart';
import 'hardware_status_pills.dart';
import 'hardware_subtitle.dart';

/// Identity, status, capabilities, and devices of one component.
class HardwareHeader extends StatelessWidget {
  const HardwareHeader(this.component, {super.key});

  final HardwareComponentUiState component;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final s = strings.hardware;
    final c = component;
    return WeCard(
      title: componentName(strings, c.id),
      trailing: Icon(
        componentIcon(c.id),
        size: WeSizes.iconLarge,
        color: colors.muted,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (c.model != null) ...[
            Text(c.model!, style: TextStyle(color: colors.muted)),
            const SizedBox(height: WeSizes.unit * 1.5),
          ],
          HardwareStatusPills(c),
          const SizedBox(height: WeSizes.unit * 2),
          HardwareSubtitle(s.capabilities),
          HardwareCapabilityChips(c.capabilities),
          if (c.devices.isNotEmpty) ...[
            const SizedBox(height: WeSizes.unit * 2),
            HardwareSubtitle(s.devices),
            for (final (i, d) in c.devices.indexed) ...[
              if (i > 0) const Divider(height: 1),
              HardwareDeviceTile(d, lost: c.lostDevices.contains(d.id)),
            ],
          ],
        ],
      ),
    );
  }
}
