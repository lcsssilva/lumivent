import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/status_tone.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../alerts/alerts.dart'
    show Alert, AlertSeverity, alertSubject, alertTitle;
import '../view_models/dashboard_alerts_ui_state.dart';
import 'dashboard_card.dart';
import 'dashboard_note.dart';

/// Alerts summary: the active alerts with their subject, or that none is
/// active, alerts are off, or the master switch is disabled.
class DashboardAlertsCard extends StatelessWidget {
  const DashboardAlertsCard({
    super.key,
    required this.alerts,
    required this.onOpen,
  });

  final DashboardAlertsUiState alerts;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    Widget row(Alert alert) {
      final kind = alert.key.kind;
      final subject = alertSubject(alert, strings);
      final critical = kind.severity == AlertSeverity.critical;
      final tone = critical ? StatusTone.danger : StatusTone.warn;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: WeSizes.unit / 2),
        child: Row(
          children: [
            Icon(
              tone.icon,
              size: WeSizes.iconMedium,
              color: tone.color(colors),
            ),
            const SizedBox(width: WeSizes.unit),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: alertTitle(kind, strings),
                  children: [
                    if (subject != null && subject.isNotEmpty)
                      TextSpan(
                        text: ' · $subject',
                        style: TextStyle(color: colors.muted),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    return DashboardCard(
      title: strings.alerts.dashboardTitle,
      icon: Icons.notifications_outlined,
      onOpen: onOpen,
      child: !alerts.enabled
          ? DashboardNote(strings.alerts.dashboardOff)
          : !alerts.hasAlerts
          ? DashboardNote(strings.alerts.dashboardNone)
          : Semantics(
              container: true,
              label: strings.alerts.activeCount(alerts.count),
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final alert in alerts.listed) row(alert),
                    if (alerts.hidden > 0)
                      DashboardNote(
                        strings.alerts.dashboardMore(alerts.hidden),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
