import 'package:material_ui/material_ui.dart';

import '../../../core/ui/lumivent_colors.dart';
import '../../../core/ui/we_sizes.dart';
import '../../../features/devices/devices.dart';
import '../../navigation/app_route.dart';
import 'sidebar_brand.dart';
import 'sidebar_nav_item.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.route,
    required this.devices,
    this.lostDevices = const {},
    this.activeAlerts = 0,
    required this.onRoute,
  });

  final AppRoute route;

  /// Last device detection, `null` while the first scan runs.
  final DeviceSnapshot? devices;

  /// Ids of the devices that disappeared during this session.
  final Set<String> lostDevices;

  /// Number of active alerts shown next to the Alerts destination.
  final int activeAlerts;

  final ValueChanged<AppRoute> onRoute;

  static const _main = [
    AppRoute.dashboard,
    AppRoute.hardware,
    AppRoute.history,
    AppRoute.lighting,
    AppRoute.cooling,
    AppRoute.profiles,
    AppRoute.alerts,
    AppRoute.diagnostics,
    AppRoute.explore,
  ];

  @override
  Widget build(BuildContext context) {
    void go(AppRoute r) => onRoute(r);

    return Container(
      width: WeSizes.sidebarWidth,
      color: context.colors.surface,
      padding: const EdgeInsets.symmetric(horizontal: WeSizes.unit * 1.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SidebarBrand(),
          // The destinations come first: in a short window the device summary
          // is what scrolls out of view, not a page.
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final r in _main)
                            SidebarNavItem(
                              route: r,
                              selected: r == route,
                              badgeCount:
                                  r == AppRoute.alerts && activeAlerts > 0
                                  ? activeAlerts
                                  : null,
                              onTap: () => go(r),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: WeSizes.unit * 1.5),
                        child: DeviceSummary(
                          snapshot: devices,
                          lostDevices: lostDevices,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 24),
          SidebarNavItem(
            route: AppRoute.settings,
            selected: route == AppRoute.settings,
            onTap: () => go(AppRoute.settings),
          ),
          const SizedBox(height: WeSizes.unit * 1.5),
        ],
      ),
    );
  }
}
