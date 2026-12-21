import 'package:material_ui/material_ui.dart';

import '../../core/i18n/app_strings.dart';

/// A destination of the app: its URL, sidebar icon, and catalog labels.
///
/// The enum names the page; [path] is what the router matches. A new
/// destination adds a value here and a route in `router.dart`, so the sidebar,
/// the address, and the page cannot disagree.
enum AppRoute {
  dashboard(Icons.dashboard_outlined, '/dashboard'),
  hardware(Icons.developer_board_outlined, '/hardware'),
  history(Icons.timeline_outlined, '/history'),
  lighting(Icons.auto_awesome_outlined, '/lighting'),
  cooling(Icons.toys_outlined, '/cooling'),
  profiles(Icons.bookmarks_outlined, '/profiles'),
  alerts(Icons.notifications_outlined, '/alerts'),
  diagnostics(Icons.troubleshoot_outlined, '/diagnostics'),
  explore(Icons.explore_outlined, '/explore'),
  settings(Icons.settings_outlined, '/settings');

  const AppRoute(this.icon, this.path);
  final IconData icon;
  final String path;

  /// The destination for a router location. An unknown address opens the
  /// Dashboard instead of an error page, which a desktop window never needs.
  /// A detail address (`/hardware/gpu`) belongs to its list's destination.
  static AppRoute fromLocation(String location) {
    final path = _canonical(location);
    for (final route in values) {
      if (route.path == path || path.startsWith('${route.path}/')) {
        // Only destinations that have detail pages accept a deeper address.
        if (route.path == path || route.hasDetail) return route;
      }
    }
    return dashboard;
  }

  /// The address the router settles on for [location]: no trailing slash, and
  /// the Dashboard for anything that is not a destination or a detail page.
  static String canonicalLocation(String location) {
    final path = _canonical(location);
    final route = fromLocation(path);
    return route.path == path || route.isDetailPath(path) ? path : route.path;
  }

  /// Whether this destination has `<path>/<id>` pages.
  bool get hasDetail => this == hardware;

  /// Whether [location] is `<path>/<id>` of this destination.
  bool isDetailPath(String location) =>
      hasDetail &&
      location.startsWith('$path/') &&
      !location.substring(path.length + 1).contains('/');

  /// The list a detail page returns to, or `null` when [location] is not a
  /// detail page.
  static AppRoute? listOf(String location) {
    final path = _canonical(location);
    for (final route in values) {
      if (route.isDetailPath(path)) return route;
    }
    return null;
  }

  static String _canonical(String location) =>
      location.endsWith('/') && location.length > 1
      ? location.substring(0, location.length - 1)
      : location;
}

extension AppRouteStrings on AppRoute {
  String label(AppStrings s) => switch (this) {
    AppRoute.dashboard => s.shell.dashboard,
    AppRoute.hardware => s.shell.hardware,
    AppRoute.history => s.shell.history,
    AppRoute.lighting => s.shell.lighting,
    AppRoute.cooling => s.shell.cooling,
    AppRoute.profiles => s.shell.profiles,
    AppRoute.alerts => s.shell.alerts,
    AppRoute.diagnostics => s.shell.diagnostics,
    AppRoute.explore => s.shell.explore,
    AppRoute.settings => s.shell.settings,
  };

  String subtitle(AppStrings s) => switch (this) {
    AppRoute.dashboard => s.shell.dashboardSubtitle,
    AppRoute.hardware => s.shell.hardwareSubtitle,
    AppRoute.history => s.shell.historySubtitle,
    AppRoute.lighting => s.shell.lightingSubtitle,
    AppRoute.cooling => s.shell.coolingSubtitle,
    AppRoute.profiles => s.shell.profilesSubtitle,
    AppRoute.alerts => s.shell.alertsSubtitle,
    AppRoute.diagnostics => s.shell.diagnosticsSubtitle,
    AppRoute.explore => s.shell.exploreSubtitle,
    AppRoute.settings => s.shell.settingsSubtitle,
  };
}
