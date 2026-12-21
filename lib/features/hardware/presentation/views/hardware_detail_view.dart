import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/we_sizes.dart';
import '../view_models/hardware_component_id.dart';
import '../view_models/hardware_detail_view_model.dart';
import '../widgets/hardware_board_card.dart';
import '../widgets/hardware_cpu_card.dart';
import '../widgets/hardware_fan_hub_card.dart';
import '../widgets/hardware_gpu_card.dart';
import '../widgets/hardware_header.dart';
import '../widgets/hardware_memory_card.dart';
import '../widgets/hardware_not_found.dart';
import '../widgets/hardware_outputs_card.dart';
import '../../../../core/ui/no_reading.dart';
import '../widgets/ssd_section.dart';

/// One component: identity, status and capabilities, the sensor cards that
/// belong to it, and the lighting output of its devices. An unknown [slug]
/// shows a "not found" state with the way back through [onBack].
///
/// The header, the readings, and the outputs each sit in their own
/// [Consumer] and watch only their part of the state.
class HardwareDetailView extends StatelessWidget {
  const HardwareDetailView({
    super.key,
    required this.slug,
    required this.onBack,
  });

  /// The id in the address (`cpu`, `fan-hub`…).
  final String slug;

  /// Back to the Hardware list.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final provider = hardwareDetailViewModelProvider(slug);
    return LayoutBuilder(
      builder: (context, box) {
        const gap = WeSizes.unit * 2;
        // Fill the area: the shell's AnimatedSwitcher would otherwise center
        // the page.
        return SizedBox.expand(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(WeSizes.unit * 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    icon: const Icon(
                      Icons.arrow_back,
                      size: WeSizes.iconMedium,
                    ),
                    label: Text(context.strings.hardware.back),
                    onPressed: onBack,
                  ),
                ),
                const SizedBox(height: WeSizes.unit),
                Consumer(
                  builder: (context, ref, _) {
                    if (!ref.watch(provider.select((s) => s.found))) {
                      return HardwareNotFound(slug: slug, onBack: onBack);
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Consumer(
                          builder: (context, ref, _) => HardwareHeader(
                            ref.watch(provider.select((s) => s.component!)),
                          ),
                        ),
                        const SizedBox(height: gap),
                        Consumer(
                          builder: (context, ref, _) => _readings(
                            context,
                            ref,
                            box.maxWidth >= 720 ? 5 : 3,
                          ),
                        ),
                        Consumer(
                          builder: (context, ref, _) =>
                              ref.watch(
                                provider.select(
                                  (s) => s.component!.hasDeviceSlot,
                                ),
                              )
                              ? Padding(
                                  padding: const EdgeInsets.only(top: gap),
                                  child: HardwareOutputsCard(
                                    ref.watch(
                                      provider.select((s) => s.outputs),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The sensor cards of the component, dimmed under a note when the values
  /// are old.
  Widget _readings(BuildContext context, WidgetRef ref, int columns) {
    final detail = hardwareDetailViewModelProvider(slug);
    final id = ref.watch(detail.select((s) => s.component!.id));
    final readings = ref.watch(detail.select((s) => s.readings!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (readings.stale) ...[
          NoReading(context.strings.monitoring.staleReadings),
          const SizedBox(height: WeSizes.unit),
        ],
        Opacity(
          opacity: readings.stale ? .5 : 1,
          child: switch (id) {
            HardwareComponentId.cpu => HardwareCpuCard(readings),
            HardwareComponentId.gpu => HardwareGpuCard(readings),
            HardwareComponentId.motherboard => HardwareBoardCard(
              readings,
              columns: columns,
            ),
            HardwareComponentId.memory => HardwareMemoryCard(readings),
            HardwareComponentId.storage => SsdSection(
              ssds: readings.ssds,
              readAt: readings.ssdsReadAt,
              latest: readings.history.latest,
              unit: readings.temperatureUnit,
            ),
            HardwareComponentId.fanHub => HardwareFanHubCard(readings),
          },
        ),
      ],
    );
  }
}
