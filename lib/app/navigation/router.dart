import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/dashboard.dart';
import '../../features/explore/explore.dart';
import '../../features/fans/fans.dart';
import '../../features/lighting/lighting.dart';
import '../../features/monitoring/monitoring.dart';
import '../shell/views/settings_view.dart';
import '../shell/views/shell_view.dart';
import 'app_route.dart';

/// Router of the app: one [ShellRoute] renders the sidebar and the top bar for
/// every destination, so navigating keeps the shell (and its sensors, ARGB
/// switch, and scroll position) while only the page changes.
///
/// The router is created once per container and disposed with it; the shell
/// reads the location from the router instead of keeping its own route state.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoute.dashboard.path,
    // Every location resolves to a destination: an unknown address or a
    // trailing slash is redirected to the canonical path, so the window never
    // drops the shell for an error page.
    redirect: (context, state) {
      final route = AppRoute.fromLocation(state.uri.path);
      return state.uri.path == route.path ? null : route.path;
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) => ShellView(child: child),
        routes: [
          for (final route in AppRoute.values)
            GoRoute(
              path: route.path,
              // A desktop tool swaps pages without a transition: the shell
              // stays, only the content below the top bar changes.
              pageBuilder: (context, state) => NoTransitionPage<void>(
                key: state.pageKey,
                child: _viewOf(context, route),
              ),
            ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

Widget _viewOf(BuildContext context, AppRoute route) => switch (route) {
  AppRoute.dashboard => DashboardView(
    onOpen: (section) => context.go(_routeOf(section).path),
  ),
  AppRoute.monitoring => const MonitoringView(),
  AppRoute.lighting => const LightingView(),
  AppRoute.fans => const FansView(),
  AppRoute.explore => const ExploreView(),
  AppRoute.settings => const SettingsView(),
};

/// The destination each dashboard card opens. The dashboard feature cannot
/// import `lib/app/`, so it reports a section and the router maps it here.
AppRoute _routeOf(DashboardSection section) => switch (section) {
  DashboardSection.cpu ||
  DashboardSection.gpu ||
  DashboardSection.memory => AppRoute.monitoring,
  DashboardSection.cooling => AppRoute.fans,
  DashboardSection.lighting => AppRoute.lighting,
  DashboardSection.storage => AppRoute.monitoring,
};
