import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_pill.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../lighting/lighting.dart'
    show LightOutputState, deviceLabel, outputIssueLabel;
import '../hardware_labels.dart';
import '../view_models/hardware_outputs_ui_state.dart';
import '../../../../core/ui/no_reading.dart';

/// The lighting output state of a component's devices, as the engine reports
/// it: working, or why it has no output.
class HardwareOutputsCard extends StatelessWidget {
  const HardwareOutputsCard(this.outputs, {super.key});

  final HardwareOutputsUiState outputs;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    return WeCard(
      title: strings.hardware.lightingOutputs,
      trailing: Icon(
        Icons.auto_awesome_outlined,
        size: WeSizes.iconLarge,
        color: colors.muted,
      ),
      child: !outputs.known
          ? NoReading(strings.hardware.waitingOutputStatus)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, o) in outputs.outputs.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: WeSizes.unit),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                deviceLabel(strings, o.device),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (o.state != LightOutputState.ok &&
                                  o.issue != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: WeSizes.unit / 2,
                                  ),
                                  child: Text(
                                    outputIssueLabel(strings, o.issue!, o.args),
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: outputStateColor(
                                            colors,
                                            o.state,
                                          ),
                                        ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: WeSizes.unit * 2),
                        StatusPill(
                          label: outputStateLabel(strings, o.state),
                          color: outputStateColor(colors, o.state),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
