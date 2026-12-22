import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../history_labels.dart';
import '../view_models/history_range.dart';

/// Picks how far back the screen looks.
class HistoryRangeSelector extends StatelessWidget {
  const HistoryRangeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final HistoryRange selected;
  final ValueChanged<HistoryRange> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Semantics(
      label: strings.history.rangeLabel,
      child: SegmentedButton<HistoryRange>(
        showSelectedIcon: false,
        segments: [
          for (final range in HistoryRange.values)
            ButtonSegment(
              value: range,
              label: Text(rangeLabel(strings, range)),
            ),
        ],
        selected: {selected},
        onSelectionChanged: (set) => onSelected(set.single),
      ),
    );
  }
}
