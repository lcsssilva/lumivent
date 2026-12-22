import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/stat_value.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../monitoring/monitoring.dart';

class SsdLifeTile extends StatelessWidget {
  const SsdLifeTile(this.smart, {super.key});
  final NvmeSmartLog smart;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 16 * WeSizes.unit,
    child: StatValue(
      label: context.strings.monitoring.remainingLife,
      value: '${smart.lifeRemaining} %',
      footer: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: LinearProgressIndicator(
          value: smart.lifeRemaining / 100,
          minHeight: 4,
          backgroundColor: context.colors.surface2,
          color: ssdHealthColor(smart.health, context.colors),
        ),
      ),
    ),
  );
}
