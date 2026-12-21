import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/we_sizes.dart';
import '../view_models/dashboard_section.dart';
import '../view_models/dashboard_view_model.dart';
import '../widgets/dashboard_alerts_card.dart';
import '../widgets/dashboard_cooling_card.dart';
import '../widgets/dashboard_cpu_card.dart';
import '../widgets/dashboard_gpu_card.dart';
import '../widgets/dashboard_lighting_card.dart';
import '../widgets/dashboard_memory_card.dart';
import '../widgets/dashboard_note.dart';
import '../widgets/dashboard_status_strip.dart';
import '../widgets/dashboard_storage_card.dart';

/// Summary of the machine: sensors, cooling, lighting, and storage, each in a
/// card that opens its own screen through [onOpen].
///
/// Every card sits in its own [Consumer] and watches only its part of the
/// dashboard state, so a reading rebuilds the cards it changes and no others.
class DashboardView extends StatelessWidget {
  const DashboardView({super.key, required this.onOpen});

  /// A card was tapped; the app maps the section to a destination.
  final ValueChanged<DashboardSection> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        const pad = WeSizes.unit * 3, gap = WeSizes.unit * 2;
        final cols = box.maxWidth >= 1100
            ? 3
            : box.maxWidth >= 720
            ? 2
            : 1;
        final width = (box.maxWidth - 2 * pad - gap * (cols - 1)) / cols;
        Widget cell(Widget child) => SizedBox(width: width, child: child);
        // Fill the area: the shell's AnimatedSwitcher would otherwise center
        // the page.
        return SizedBox.expand(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(pad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Consumer(
                  builder: (context, ref, _) =>
                      ref.watch(
                        dashboardViewModelProvider.select(
                          (s) => s.status.stale,
                        ),
                      )
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: WeSizes.unit),
                          child: DashboardNote(
                            context.strings.monitoring.staleReadings,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                Consumer(
                  builder: (context, ref, _) => DashboardStatusStrip(
                    status: ref.watch(
                      dashboardViewModelProvider.select((s) => s.status),
                    ),
                  ),
                ),
                const SizedBox(height: gap),
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    cell(
                      Consumer(
                        builder: (context, ref, _) => DashboardCpuCard(
                          cpu: ref.watch(
                            dashboardViewModelProvider.select((s) => s.cpu),
                          ),
                          onOpen: () => onOpen(DashboardSection.cpu),
                        ),
                      ),
                    ),
                    cell(
                      Consumer(
                        builder: (context, ref, _) => DashboardGpuCard(
                          gpu: ref.watch(
                            dashboardViewModelProvider.select((s) => s.gpu),
                          ),
                          onOpen: () => onOpen(DashboardSection.gpu),
                        ),
                      ),
                    ),
                    cell(
                      Consumer(
                        builder: (context, ref, _) => DashboardMemoryCard(
                          memory: ref.watch(
                            dashboardViewModelProvider.select((s) => s.memory),
                          ),
                          onOpen: () => onOpen(DashboardSection.memory),
                        ),
                      ),
                    ),
                    cell(
                      Consumer(
                        builder: (context, ref, _) => DashboardCoolingCard(
                          cooling: ref.watch(
                            dashboardViewModelProvider.select((s) => s.cooling),
                          ),
                          onOpen: () => onOpen(DashboardSection.cooling),
                        ),
                      ),
                    ),
                    cell(
                      Consumer(
                        builder: (context, ref, _) => DashboardLightingCard(
                          lighting: ref.watch(
                            dashboardViewModelProvider.select(
                              (s) => s.lighting,
                            ),
                          ),
                          onOpen: () => onOpen(DashboardSection.lighting),
                        ),
                      ),
                    ),
                    cell(
                      Consumer(
                        builder: (context, ref, _) => DashboardStorageCard(
                          storage: ref.watch(
                            dashboardViewModelProvider.select((s) => s.storage),
                          ),
                          onOpen: () => onOpen(DashboardSection.storage),
                        ),
                      ),
                    ),
                    cell(
                      Consumer(
                        builder: (context, ref, _) => DashboardAlertsCard(
                          alerts: ref.watch(
                            dashboardViewModelProvider.select((s) => s.alerts),
                          ),
                          onOpen: () => onOpen(DashboardSection.alerts),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
