import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_strings.dart';

/// A destination of the app: its URL, sidebar icon, and catalog labels.
///
/// The enum names the page; [path] is what the router matches. A new
/// destination adds a value here and a route in `router.dart`, so the sidebar,
/// the address, and the page cannot disagree.
enum AppRoute {
  dashboard(Icons.dashboard_outlined, '/dashboard'),
  monitoring(Icons.monitor_heart_outlined, '/monitoring'),
  lighting(Icons.auto_awesome_outlined, '/lighting'),
  fans(Icons.toys_outlined, '/fans'),
  explore(Icons.explore_outlined, '/explore'),
  settings(Icons.settings_outlined, '/settings');

  const AppRoute(this.icon, this.path);
  final IconData icon;
  final String path;

  /// The destination for a router location. An unknown address opens the
  /// Dashboard instead of an error page, which a desktop window never needs.
  static AppRoute fromLocation(String location) {
    final path = location.endsWith('/') && location.length > 1
        ? location.substring(0, location.length - 1)
        : location;
    for (final route in values) {
      if (route.path == path) return route;
    }
    return dashboard;
  }
}

extension AppRouteStrings on AppRoute {
  String label(AppStrings s) => switch (this) {
    AppRoute.dashboard => s.shell.dashboard,
    AppRoute.monitoring => s.shell.monitoring,
    AppRoute.lighting => s.shell.lighting,
    AppRoute.fans => s.shell.fans,
    AppRoute.explore => s.shell.explore,
    AppRoute.settings => s.shell.settings,
  };

  String subtitle(AppStrings s) => switch (this) {
    AppRoute.dashboard => s.shell.dashboardSubtitle,
    AppRoute.monitoring => s.shell.monitoringSubtitle,
    AppRoute.lighting => s.shell.lightingSubtitle,
    AppRoute.fans => s.shell.fansSubtitle,
    AppRoute.explore => s.shell.exploreSubtitle,
    AppRoute.settings => s.shell.settingsSubtitle,
  };
}
