import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/empty_state.dart';
import '../../../../core/ui/no_reading.dart';
import '../../../../core/ui/we_sizes.dart';
import '../view_models/history_view_model.dart';
import '../widgets/history_group_card.dart';
import '../widgets/history_range_selector.dart';

/// Minimum, average, and maximum of each sensor over the chosen range, grouped
/// by component. It shows waiting, empty, and data states, and fades the
/// figures under a note when sampling stopped.
class HistoryView extends ConsumerWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(historyViewModelProvider);
    final viewModel = ref.read(historyViewModelProvider.notifier);
    final strings = context.strings;
    // Fill the area: the shell's AnimatedSwitcher would otherwise center the
    // page.
    return SizedBox.expand(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WeSizes.unit * 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                HistoryRangeSelector(
                  selected: ui.range,
                  onSelected: viewModel.selectRange,
                ),
              ],
            ),
            NoReading(strings.history.memoryOnlyNote),
            if (ui.stale) NoReading(strings.monitoring.staleReadings),
            if (ui.loading)
              NoReading(strings.history.loading)
            else if (ui.isEmpty || ui.groups.isEmpty)
              EmptyState(
                icon: Icons.timeline_outlined,
                title: strings.history.emptyTitle,
                body: strings.history.emptyBody,
              )
            else
              Opacity(
                opacity: ui.stale ? .5 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, group) in ui.groups.indexed) ...[
                      if (i > 0) const SizedBox(height: WeSizes.unit * 2),
                      HistoryGroupCard(group: group, range: ui.range),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
