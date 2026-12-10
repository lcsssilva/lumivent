import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../domain/nvme_smart_log.dart';
import '../ssd_health_color.dart';

class SsdLifeTile extends StatelessWidget {
  const SsdLifeTile(this.smart, {super.key});
  final NvmeSmartLog smart;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 128,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.strings.monitoring.remainingLife,
          style: TextStyle(color: context.colors.muted, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          '${smart.lifeRemaining} %',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: smart.lifeRemaining / 100,
            minHeight: 4,
            backgroundColor: context.colors.surface2,
            color: ssdHealthColor(smart.health, context.colors),
          ),
        ),
      ],
    ),
  );
}
