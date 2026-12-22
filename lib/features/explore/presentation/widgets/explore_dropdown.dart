import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/focus_ring.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';

class ExploreDropdown extends StatelessWidget {
  const ExploreDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.values,
    required this.onChanged,
  });

  final String? value;
  final String hint;
  final List<String> values;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: WeSizes.unit * 1.5),
    decoration: BoxDecoration(
      color: context.colors.surface2,
      borderRadius: BorderRadius.circular(WeSizes.radius),
      border: Border.all(color: context.colors.border),
    ),
    child: DropdownButtonHideUnderline(
      child: FocusRing(
        radius: BorderRadius.circular(WeSizes.radius),
        builder: (focusNode) => DropdownButton<String>(
          focusNode: focusNode,
          value: value != null && values.contains(value) ? value! : '',
          isDense: true,
          dropdownColor: context.colors.surface2,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.colors.text),
          items: [
            DropdownMenuItem(value: '', child: Text(hint)),
            for (final value in values)
              DropdownMenuItem(value: value, child: Text(value)),
          ],
          onChanged: (selected) =>
              onChanged(selected == null || selected.isEmpty ? null : selected),
        ),
      ),
    ),
  );
}
