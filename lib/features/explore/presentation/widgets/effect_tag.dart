import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/lumivent_colors.dart';

class EffectTag extends StatelessWidget {
  const EffectTag({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: context.colors.surface2,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: context.colors.border),
    ),
    child: Text(
      text,
      style: TextStyle(color: context.colors.muted, fontSize: 10.5),
    ),
  );
}
