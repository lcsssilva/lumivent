import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/focus_ring.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../devices/devices.dart' show deviceIssue;
import '../hardware_labels.dart';
import '../view_models/hardware_component_ui_state.dart';
import 'hardware_capability_summary.dart';
import 'hardware_status_pills.dart';

/// A component in the Hardware list: name, model, status, capability summary,
/// and the actionable issue of a device that is not connected. The whole row
/// opens the component through [onOpen].
class HardwareComponentRow extends StatelessWidget {
  const HardwareComponentRow({
    super.key,
    required this.component,
    required this.onOpen,
  });

  final HardwareComponentUiState component;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final c = component;
    final problem = c.problemDevice;
    final issue = problem == null ? null : deviceIssue(problem, strings);
    return FocusRing(
      radius: BorderRadius.circular(WeSizes.radius),
      builder: (focusNode) => Card(
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          hint: strings.hardware.opensDetails,
          child: InkWell(
            focusNode: focusNode,
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.all(WeSizes.unit * 2.5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(componentIcon(c.id), color: colors.muted, size: 24),
                  const SizedBox(width: WeSizes.unit * 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          componentName(strings, c.id),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (c.model != null) ...[
                          const SizedBox(height: WeSizes.tight),
                          Text(
                            c.model!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.muted),
                          ),
                        ],
                        const SizedBox(height: WeSizes.unit * 1.5),
                        HardwareStatusPills(c),
                        const SizedBox(height: WeSizes.unit * 1.5),
                        HardwareCapabilitySummary(c.capabilities),
                        if (issue != null)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: WeSizes.unit / 2,
                            ),
                            child: Text(
                              issue,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.warn),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: WeSizes.unit),
                  Icon(Icons.chevron_right, color: colors.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
