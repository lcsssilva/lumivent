import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';

/// Says that alerts are off, so an empty list is not read as "all is well".
class AlertsOffNotice extends StatelessWidget {
  const AlertsOffNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings.alerts;
    return WeCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.notifications_off_outlined, color: context.colors.warn),
          const SizedBox(width: WeSizes.unit * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.offTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: WeSizes.tight),
                Text(
                  s.offNotice,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.colors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
