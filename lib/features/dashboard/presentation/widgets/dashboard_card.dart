import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/stale_mark.dart';
import '../../../../core/ui/focus_ring.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';

/// Frame of a dashboard section: a title, an icon, and the section's content.
/// With [onOpen] the whole card opens the section's screen; [stale] marks a
/// card whose readings are old.
class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.onOpen,
    this.stale = false,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final VoidCallback? onOpen;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final content = WeCard(
      flat: true,
      padding: const EdgeInsets.all(WeSizes.unit * 2.5),
      title: title,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stale) ...[
            StaleMark(context.strings.monitoring.staleReadings),
            const SizedBox(width: WeSizes.unit),
          ],
          Icon(icon, size: WeSizes.iconLarge, color: context.colors.muted),
        ],
      ),
      child: child,
    );
    if (onOpen == null) {
      return Card(clipBehavior: Clip.antiAlias, child: content);
    }
    // Around the card: its border is painted over the content.
    return FocusRing(
      radius: BorderRadius.circular(WeSizes.radius),
      builder: (focusNode) => Card(
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          hint: context.strings.dashboard.opensDetails,
          child: InkWell(focusNode: focusNode, onTap: onOpen, child: content),
        ),
      ),
    );
  }
}
