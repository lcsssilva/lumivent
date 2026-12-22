import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_pill.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../domain/alert_severity.dart';
import '../alerts_labels.dart';

/// One alert or history entry: icon, title, severity word, detail, and time.
/// With [onOpen] it offers a button to the screen that explains it.
class AlertTile extends StatelessWidget {
  const AlertTile({
    super.key,
    required this.severity,
    required this.title,
    required this.detail,
    required this.timeText,
    this.onOpen,
  });

  final AlertSeverity severity;
  final String title;
  final String detail;
  final String timeText;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    final color = severityColor(severity, colors);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(severityIcon(severity), color: color, size: 22),
          const SizedBox(width: WeSizes.unit * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: WeSizes.unit,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    StatusPill(
                      label: severityLabel(severity, strings),
                      color: color,
                    ),
                  ],
                ),
                const SizedBox(height: WeSizes.tight),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.muted),
                ),
                const SizedBox(height: WeSizes.tight),
                Text(
                  timeText,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          if (onOpen != null)
            TextButton(onPressed: onOpen, child: Text(strings.alerts.open)),
        ],
      ),
    );
  }
}
