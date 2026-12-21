import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings_scope.dart';
import '../../../core/ui/lumivent_colors.dart';
import '../../navigation/app_route.dart';
import '../../navigation/route_shortcuts.dart';
import '../../../core/ui/we_sizes.dart';

part 'sidebar_nav_item_state.dart';

class SidebarNavItem extends StatefulWidget {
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
  State<SidebarNavItem> createState() => _SidebarNavItemState();
}
