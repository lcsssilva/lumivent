import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings_scope.dart';
import '../../../core/ui/focus_ring.dart';
import '../../../core/ui/lumivent_colors.dart';
import '../../navigation/app_route.dart';
import '../../navigation/route_shortcuts.dart';
import '../../../core/ui/we_sizes.dart';

class SidebarNavItem extends StatelessWidget {
  const SidebarNavItem({
    super.key,
    required this.route,
    required this.selected,
    this.badgeCount,
    required this.onTap,
  });
  final AppRoute route;
  final bool selected;

  /// Count shown as a badge at the end of the item; `null` hides it.
  final int? badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = route.label(context.strings);
    final keys = shortcutLabelOf(route);
    final fg = selected ? context.colors.text : context.colors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: WeSizes.unit / 2),
      child: Material(
        color: selected ? context.colors.surface2 : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: keys == null
              ? label
              : context.strings.shell.routeShortcutTooltip(label, keys),
          child: FocusRing(
            radius: BorderRadius.circular(8),
            builder: (focusNode) => InkWell(
              focusNode: focusNode,
              borderRadius: BorderRadius.circular(8),
              hoverColor: context.colors.surface2,
              onTap: onTap,
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(
                  horizontal: WeSizes.unit * 1.5,
                ),
                decoration: selected
                    ? BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: context.colors.accent,
                            width: 3,
                          ),
                        ),
                      )
                    : null,
                child: Row(
                  children: [
                    Icon(
                      route.icon,
                      size: WeSizes.iconLarge,
                      color: selected ? context.colors.accentHover : fg,
                    ),
                    const SizedBox(width: WeSizes.unit * 1.5),
                    Expanded(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: fg,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (badgeCount != null) ...[
                      const SizedBox(width: WeSizes.unit),
                      Semantics(
                        label: context.strings.alerts.activeCount(badgeCount!),
                        child: ExcludeSemantics(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: WeSizes.unit,
                              vertical: WeSizes.tight,
                            ),
                            decoration: BoxDecoration(
                              color: context.colors.danger.withValues(
                                alpha: .15,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$badgeCount',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: context.colors.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
