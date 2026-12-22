import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';

class HardwareSubtitle extends StatelessWidget {
  const HardwareSubtitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: WeSizes.unit * 1.5),
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: context.colors.muted,
        fontWeight: FontWeight.w600,
        letterSpacing: .6,
      ),
    ),
  );
}
