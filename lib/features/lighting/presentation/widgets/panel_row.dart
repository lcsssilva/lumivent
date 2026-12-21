import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/we_sizes.dart';

/// Row with a label on the left and a control on the right.
class PanelRow extends StatelessWidget {
  const PanelRow({super.key, required this.label, required this.control});
  final String label;
  final Widget control;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: WeSizes.unit / 2),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        control,
      ],
    ),
  );
}
