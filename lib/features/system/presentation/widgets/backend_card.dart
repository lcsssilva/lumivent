import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_pill.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';

/// Where the data comes from (hardware or simulation) and whether the
/// telemetry is arriving, with the button that copies the whole report.
class BackendCard extends StatelessWidget {
  const BackendCard({
    super.key,
    required this.simulated,
    required this.stale,
    required this.onCopyReport,
  });

  final bool simulated;
  final bool stale;
  final VoidCallback onCopyReport;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final s = strings.system;
    final colors = context.colors;
    return WeCard(
      title: s.backendTitle,
      trailing: OutlinedButton.icon(
        icon: const Icon(Icons.copy_outlined, size: WeSizes.iconMedium),
        label: Text(s.copyReport),
        onPressed: onCopyReport,
      ),
      child: Column(
        children: [
          _row(
            s.dataSource,
            StatusPill(
              label: simulated ? strings.shell.simulatedData : s.realHardware,
              color: simulated ? colors.warn : colors.ok,
            ),
          ),
          _row(
            s.telemetry,
            StatusPill(
              label: stale ? s.telemetryStale : s.telemetryLive,
              color: stale ? colors.warn : colors.ok,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _row(String label, Widget pill) => Padding(
    padding: const EdgeInsets.symmetric(vertical: WeSizes.unit / 2),
    child: Row(
      children: [
        SizedBox(width: 220, child: Text(label)),
        pill,
      ],
    ),
  );
}
