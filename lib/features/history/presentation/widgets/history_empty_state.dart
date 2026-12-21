import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';

/// Shown when the trend has no readings in the range yet.
class HistoryEmptyState extends StatelessWidget {
  const HistoryEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings.history;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit * 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.timeline_outlined, color: context.colors.muted),
          const SizedBox(width: WeSizes.unit * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.emptyTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  s.emptyBody,
                  style: TextStyle(color: context.colors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
