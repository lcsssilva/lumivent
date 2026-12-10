import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings_scope.dart';
import '../../../core/ui/lumivent_colors.dart';
import '../../navigation/app_route.dart';

class SidebarNavItem extends StatelessWidget {
  const SidebarNavItem({
    super.key,
    required this.route,
    required this.selected,
    required this.onTap,
  });
  final AppRoute route;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? context.colors.text : context.colors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? context.colors.surface2 : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          hoverColor: context.colors.surface2,
          onTap: onTap,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: selected
                ? BoxDecoration(
                    border: Border(
                      left: BorderSide(color: context.colors.accent, width: 3),
                    ),
                  )
                : null,
            child: Row(
              children: [
                Icon(
                  route.icon,
                  size: 20,
                  color: selected ? context.colors.accentHover : fg,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    route.label(context.strings),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
