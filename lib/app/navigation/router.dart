import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alerts/alerts.dart';
import '../../features/dashboard/dashboard.dart';
import '../../features/explore/explore.dart';
import '../../features/fans/fans.dart';
import '../../features/hardware/hardware.dart';
import '../../features/history/history.dart';
import '../../features/lighting/lighting.dart';
import '../../features/profiles/profiles.dart';
import '../../features/system/system.dart';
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
      final location = AppRoute.canonicalLocation(state.uri.path);
      return state.uri.path == location ? null : location;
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
              routes: [
                if (route.hasDetail)
                  GoRoute(
                    path: ':id',
                    pageBuilder: (context, state) => NoTransitionPage<void>(
                      key: state.pageKey,
                      child: HardwareDetailView(
                        slug: state.pathParameters['id']!,
                        onBack: () => context.go(AppRoute.hardware.path),
                      ),
                    ),
                  ),
              ],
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
    onOpen: (section) => context.go(_locationOf(section)),
  ),
  AppRoute.hardware => HardwareView(
    onOpen: (id) => context.go('${AppRoute.hardware.path}/$id'),
  ),
  AppRoute.history => const HistoryView(),
  AppRoute.lighting => const LightingView(),
  AppRoute.cooling => const FansView(),
  AppRoute.profiles => const ProfilesView(),
  AppRoute.alerts => AlertsView(
    onOpen: (area) => context.go(_locationOfAlertArea(area)),
  ),
  AppRoute.diagnostics => const DiagnosticsView(),
  AppRoute.explore => const ExploreView(),
  AppRoute.settings => const SettingsView(),
};

/// The address each dashboard card opens. The dashboard feature cannot
/// import `lib/app/`, so it reports a section and the router maps it here.
String _locationOf(DashboardSection section) => switch (section) {
  DashboardSection.cpu => '${AppRoute.hardware.path}/cpu',
  DashboardSection.gpu => '${AppRoute.hardware.path}/gpu',
  DashboardSection.memory => '${AppRoute.hardware.path}/memory',
  DashboardSection.storage => '${AppRoute.hardware.path}/storage',
  DashboardSection.cooling => AppRoute.cooling.path,
  DashboardSection.lighting => AppRoute.lighting.path,
  DashboardSection.alerts => AppRoute.alerts.path,
};

/// The address an active alert opens: its component or the screen that
/// explains the condition.
String _locationOfAlertArea(AlertArea area) => switch (area) {
  AlertArea.cpu => '${AppRoute.hardware.path}/cpu',
  AlertArea.gpu => '${AppRoute.hardware.path}/gpu',
  AlertArea.memory => '${AppRoute.hardware.path}/memory',
  AlertArea.storage => '${AppRoute.hardware.path}/storage',
  AlertArea.motherboard => '${AppRoute.hardware.path}/motherboard',
  AlertArea.fanHub => '${AppRoute.hardware.path}/fan-hub',
  AlertArea.cooling => AppRoute.cooling.path,
  AlertArea.hardware => AppRoute.hardware.path,
};
