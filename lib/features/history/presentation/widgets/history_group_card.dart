import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../hardware/hardware.dart' show componentIcon, componentName;
import '../view_models/history_group_ui_state.dart';
import '../view_models/history_range.dart';
import 'history_metric_row.dart';
import '../../../../core/ui/we_sizes.dart';

/// The metrics of one component, each with its figures and chart.
class HistoryGroupCard extends StatelessWidget {
  const HistoryGroupCard({super.key, required this.group, required this.range});

  final HistoryGroupUiState group;
  final HistoryRange range;

  @override
  Widget build(BuildContext context) => WeCard(
    title: componentName(context.strings, group.component),
    trailing: Icon(
      componentIcon(group.component),
      size: WeSizes.iconLarge,
      color: context.colors.muted,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, metric) in group.metrics.indexed) ...[
          if (i > 0) const Divider(height: 1),
          HistoryMetricRow(metric: metric, range: range),
        ],
      ],
    ),
  );
}
