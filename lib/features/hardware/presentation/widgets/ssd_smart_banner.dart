import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../monitoring/monitoring.dart';
import '../ssd_error_text.dart';

class SsdSmartBanner extends StatelessWidget {
  const SsdSmartBanner(this.ssds, {super.key});
  final List<SsdInfo> ssds;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final reasons = {
      for (final ssd in ssds)
        if (ssd.smartError case final error?) ssdErrorText(error, strings),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: WeSizes.unit * 1.5),
      padding: const EdgeInsets.all(WeSizes.unit * 1.5),
      decoration: BoxDecoration(
        color: context.colors.warn.withValues(alpha: .1),
        border: Border.all(color: context.colors.warn.withValues(alpha: .4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: context.colors.warn,
            size: WeSizes.iconLarge,
          ),
          const SizedBox(width: WeSizes.unit * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.monitoring.smartUnavailable),
                const SizedBox(height: WeSizes.tight),
                Text(
                  reasons.join(' · '),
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
