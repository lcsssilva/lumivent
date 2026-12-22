import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../devices/devices.dart' show DeviceConflictBanner;
import '../view_models/hardware_component_id.dart';
import '../view_models/hardware_view_model.dart';
import '../widgets/hardware_component_row.dart';
import '../../../../core/ui/stale_mark.dart';

/// Every hardware component with its identity, status, and capabilities; a
/// row opens the component's detail through [onOpen].
///
/// Each row sits in its own [Consumer] and watches only its component, so a
/// reading rebuilds the rows it changes and no others.
class HardwareView extends StatelessWidget {
  const HardwareView({super.key, required this.onOpen});

  /// A component was tapped; the app maps its id (`cpu`, `fan-hub`…) to the
  /// address of its detail.
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    // Fill the area: the shell's AnimatedSwitcher would otherwise center the
    // page.
    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WeSizes.unit * 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Consumer(
              builder: (context, ref, _) =>
                  ref.watch(hardwareViewModelProvider.select((s) => s.stale))
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: WeSizes.unit),
                      child: StaleMark(
                        context.strings.monitoring.staleReadings,
                        showLabel: true,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            Consumer(
              builder: (context, ref, _) {
                // A short list of names: rebuilding it per sample is cheap.
                final conflicts = ref.watch(
                  hardwareViewModelProvider.select((s) => s.conflicts),
                );
                return conflicts.isEmpty
                    ? const SizedBox.shrink()
                    : DeviceConflictBanner(conflicts);
              },
            ),
            for (final (i, id) in HardwareComponentId.values.indexed) ...[
              if (i > 0) const SizedBox(height: WeSizes.unit * 2),
              Consumer(
                builder: (context, ref, _) => HardwareComponentRow(
                  component: ref.watch(
                    hardwareViewModelProvider.select((s) => s.components[i]),
                  ),
                  onOpen: () => onOpen(id.slug),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
