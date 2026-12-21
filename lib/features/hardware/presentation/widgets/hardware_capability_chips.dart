import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../hardware_labels.dart';
import '../view_models/hardware_capability_ui_state.dart';
import '../../../../core/ui/we_sizes.dart';

/// Every capability of a component as a chip; one that cannot be used now is
/// muted and named as unavailable.
class HardwareCapabilityChips extends StatelessWidget {
  const HardwareCapabilityChips(this.capabilities, {super.key});

  final List<HardwareCapabilityUiState> capabilities;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    if (capabilities.isEmpty) {
      return Text(
        strings.hardware.noCapabilities,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: colors.muted),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in capabilities)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: WeSizes.unit,
              vertical: WeSizes.unit / 2,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: colors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              capabilityText(strings, c),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: c.usable ? colors.text : colors.muted),
            ),
          ),
      ],
    );
  }
}
