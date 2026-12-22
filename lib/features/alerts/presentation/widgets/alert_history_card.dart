import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../preferences/preferences.dart' show TemperatureUnit;
import '../../application/alert_messages.dart';
import '../../domain/alert_record.dart';
import '../../../../core/ui/clock_format.dart';
import 'alert_tile.dart';

/// Alerts that cleared since the app started. The history lives in memory
/// only and the card says so.
class AlertHistoryCard extends StatelessWidget {
  const AlertHistoryCard({
    super.key,
    required this.history,
    required this.unit,
  });

  final List<AlertRecord> history;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return WeCard(
      title: strings.alerts.historyTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.alerts.historyHint,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.colors.muted),
          ),
          const SizedBox(height: WeSizes.unit),
          if (history.isEmpty)
            Text(strings.alerts.noHistory)
          else
            for (final (i, record) in history.indexed)
              AlertTile(
                key: ValueKey('history-$i-${record.alert.key.id}'),
                severity: record.alert.severity,
                title: alertTitle(record.alert.key.kind, strings),
                detail: alertDetail(record.alert, strings, unit),
                timeText: strings.alerts.clearedBetween(
                  formatClock(record.alert.since),
                  formatClock(record.resolvedAt),
                ),
              ),
        ],
      ),
    );
  }
}
