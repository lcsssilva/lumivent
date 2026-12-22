import 'package:material_ui/material_ui.dart';

import 'lumivent_colors.dart';
import 'we_sizes.dart';

/// Settings row: label and description on the left, control on the right.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.control,
  });
  final String title;
  final Widget? subtitle;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    // A switch has no text of its own: it is announced with its row.
    final row = _row(context);
    return control is Switch ? MergeSemantics(child: row) : row;
  }

  Widget _row(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: WeSizes.unit),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
              if (subtitle != null) ...[
                const SizedBox(height: WeSizes.tight),
                DefaultTextStyle.merge(
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.colors.muted),
                  child: subtitle!,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: WeSizes.unit * 2),
        control,
      ],
    ),
  );
}
