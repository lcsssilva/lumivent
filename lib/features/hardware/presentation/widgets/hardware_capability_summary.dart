import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../hardware_labels.dart';
import '../view_models/hardware_capability_ui_state.dart';

/// One line with the capabilities of a component; the ones that cannot be used
/// now say so.
class HardwareCapabilitySummary extends StatelessWidget {
  const HardwareCapabilitySummary(this.capabilities, {super.key});

  final List<HardwareCapabilityUiState> capabilities;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Text(
      capabilities.isEmpty
          ? strings.hardware.noCapabilities
          : capabilities.map((c) => capabilityText(strings, c)).join(' · '),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: context.colors.muted),
    );
  }
}
