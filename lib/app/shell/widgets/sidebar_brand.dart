import 'package:material_ui/material_ui.dart';

import '../../../core/ui/lumivent_colors.dart';
import '../../../core/ui/we_sizes.dart';

class SidebarBrand extends StatelessWidget {
  const SidebarBrand({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: WeSizes.topbarHeight,
    child: Row(
      children: [
        const SizedBox(width: WeSizes.unit / 2),
        Transform.rotate(
          angle: .785398,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [context.colors.accentHover, context.colors.brandEnd],
              ),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        const SizedBox(width: WeSizes.unit * 1.5),
        Text(
          'Lumivent',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
