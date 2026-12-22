import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/focus_ring.dart';
import '../../../../core/ui/lumivent_colors.dart';

/// Compact dropdown used by panels; a [value] not in [items] shows as empty.
class PanelDropdown<T> extends StatelessWidget {
  const PanelDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });
  final T? value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => FocusRing(
    radius: BorderRadius.circular(8),
    builder: (focusNode) => DropdownButton<T>(
      focusNode: focusNode,
      value: items.contains(value) ? value : null,
      isDense: true,
      underline: const SizedBox.shrink(),
      dropdownColor: context.colors.surface2,
      borderRadius: BorderRadius.circular(8),
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: context.colors.text),
      items: [
        for (final i in items)
          DropdownMenuItem<T>(value: i, child: Text(labelOf(i))),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    ),
  );
}
