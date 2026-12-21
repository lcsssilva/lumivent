import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/sparkline.dart';
import '../../../../core/ui/stat_value.dart';
import '../../../../core/ui/we_sizes.dart';

/// A small value with a label and, optionally, its own history.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.series,
    this.min,
    this.max,
    this.color,
  });

  final String label;
  final String value;
  final List<double?>? series;
  final double? min, max;
  final Color? color;

  @override
  Widget build(BuildContext context) => StatValue(
    label: label,
    value: value,
    footer: series == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: WeSizes.unit / 2),
            child: Sparkline(
              values: series!,
              height: 22,
              min: min,
              max: max,
              color: color ?? context.colors.accent,
            ),
          ),
  );
}
