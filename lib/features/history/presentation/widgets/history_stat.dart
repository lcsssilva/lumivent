import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/lumivent_colors.dart';

/// A small label above a figure (Now, Min, Avg, Max).
class HistoryStat extends StatelessWidget {
  const HistoryStat({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: TextStyle(color: context.colors.muted, fontSize: 11.5),
      ),
      const SizedBox(height: 2),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
    ],
  );
}
