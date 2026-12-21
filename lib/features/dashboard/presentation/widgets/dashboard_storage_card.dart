import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../monitoring/monitoring.dart' show ssdHealthColor;
import '../view_models/dashboard_storage_ui_state.dart';
import 'dashboard_card.dart';
import 'dashboard_note.dart';
import '../../../../core/ui/stat_value.dart';

/// Storage summary: number of drives, hottest temperature, and worst health.
class DashboardStorageCard extends StatelessWidget {
  const DashboardStorageCard({
    super.key,
    required this.storage,
    required this.onOpen,
  });

  final DashboardStorageUiState storage;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final health = storage.worstHealth;
    return DashboardCard(
      title: strings.monitoring.storage,
      icon: Icons.save_outlined,
      dimmed: storage.stale,
      onOpen: onOpen,
      child: storage.loading
          ? DashboardNote(strings.monitoring.readingSsds)
          : storage.empty
          ? DashboardNote(strings.monitoring.noNvme)
          : Wrap(
              spacing: WeSizes.unit * 4,
              runSpacing: WeSizes.unit * 1.5,
              children: [
                StatValue(
                  label: 'NVMe',
                  value: strings.dashboard.driveCount(storage.driveCount),
                ),
                StatValue(
                  label: strings.dashboard.hottest,
                  value: storage.hottestText(),
                ),
                StatValue(
                  label: strings.dashboard.health,
                  value: storage.healthText(strings),
                  color: health == null
                      ? colors.muted
                      : ssdHealthColor(health, colors),
                ),
              ],
            ),
    );
  }
}
