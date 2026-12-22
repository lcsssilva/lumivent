import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/status_tone.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../preferences/preferences.dart' show TemperatureUnit;
import '../../application/alert_messages.dart';
import '../../domain/alert.dart';
import '../../domain/alert_area.dart';
import '../../../../core/ui/clock_format.dart';
import 'alert_tile.dart';
import '../../../../core/ui/we_sizes.dart';

/// The alerts that are active now, or a plain "no active alerts" line.
class ActiveAlertsCard extends StatelessWidget {
  const ActiveAlertsCard({
    super.key,
    required this.alerts,
    required this.unit,
    required this.onOpen,
  });

  final List<Alert> alerts;
  final TemperatureUnit unit;
  final ValueChanged<AlertArea> onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return WeCard(
      title: strings.alerts.activeTitle,
      child: alerts.isEmpty
          ? Row(
              children: [
                Icon(
                  StatusTone.ok.icon,
                  color: StatusTone.ok.color(context.colors),
                ),
                const SizedBox(width: WeSizes.unit),
                Expanded(child: Text(strings.alerts.noActive)),
              ],
            )
          : Column(
              children: [
                for (final alert in alerts)
                  AlertTile(
                    key: ValueKey(alert.key.id),
                    severity: alert.severity,
                    title: alertTitle(alert.key.kind, strings),
                    detail: alertDetail(alert, strings, unit),
                    timeText: strings.alerts.activeSince(
                      formatClock(alert.since),
                    ),
                    onOpen: () => onOpen(alert.area),
                  ),
              ],
            ),
    );
  }
}
