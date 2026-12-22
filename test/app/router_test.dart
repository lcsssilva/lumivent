import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/navigation/app_route.dart';
import 'package:lumivent/app/navigation/router.dart';
import 'package:lumivent/app/shell/views/settings_view.dart';
import 'package:lumivent/app/shell/widgets/sidebar.dart';
import 'package:lumivent/app/shell/widgets/sidebar_nav_item.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/dashboard/dashboard.dart';
import 'package:lumivent/features/explore/explore.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/hardware/hardware.dart';
import 'package:lumivent/features/history/history.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/profiles/profiles.dart';

import '../fake_engine.dart';
import '../features/monitoring/smart_fixture.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  group('AppRoute', () {
    test('every destination has a distinct absolute path', () {
      final paths = AppRoute.values.map((r) => r.path).toList();
      expect(paths.toSet(), hasLength(paths.length));
      expect(paths.every((p) => p.startsWith('/')), isTrue);
    });

    test('the location resolves to its destination', () {
      for (final route in AppRoute.values) {
        expect(AppRoute.fromLocation(route.path), route);
      }
      expect(AppRoute.fromLocation('/lighting/'), AppRoute.lighting);
    });

    test('an unknown location opens the Dashboard', () {
      expect(AppRoute.fromLocation('/made-up'), AppRoute.dashboard);
      expect(AppRoute.fromLocation(''), AppRoute.dashboard);
      expect(
        AppRoute.fromLocation('/monitoring'),
        AppRoute.dashboard,
        reason: 'Monitoring was replaced by Hardware',
      );
    });

    test('a hardware detail address belongs to Hardware', () {
      expect(AppRoute.fromLocation('/hardware/gpu'), AppRoute.hardware);
      expect(AppRoute.fromLocation('/hardware/gpu/'), AppRoute.hardware);
      expect(AppRoute.fromLocation('/hardware/nope'), AppRoute.hardware);
      expect(AppRoute.fromLocation('/lighting/gpu'), AppRoute.dashboard);
      expect(AppRoute.fromLocation('/hardwarefoo'), AppRoute.dashboard);
    });

    test('canonical locations keep details and drop slashes and junk', () {
      expect(AppRoute.canonicalLocation('/hardware/gpu'), '/hardware/gpu');
      expect(AppRoute.canonicalLocation('/hardware/gpu/'), '/hardware/gpu');
      expect(AppRoute.canonicalLocation('/hardware/'), '/hardware');
      expect(AppRoute.canonicalLocation('/hardware/a/b'), '/hardware');
      expect(AppRoute.canonicalLocation('/lighting/x'), '/dashboard');
      expect(AppRoute.canonicalLocation('/monitoring'), '/dashboard');
      expect(AppRoute.canonicalLocation('/cooling/'), '/cooling');
      expect(AppRoute.canonicalLocation('/fans'), '/dashboard');
      expect(AppRoute.canonicalLocation('/fans/'), '/dashboard');
    });

    test('Hardware follows the Dashboard in the sidebar order', () {
      expect(AppRoute.values[1], AppRoute.hardware);
      expect(AppRoute.hardware.path, '/hardware');
    });

    test('Profiles sit between Lighting and Explore', () {
      expect(AppRoute.profiles.path, '/profiles');
      expect(AppRoute.profiles.index, greaterThan(AppRoute.lighting.index));
      expect(AppRoute.profiles.index, lessThan(AppRoute.explore.index));
      expect(AppRoute.profiles.label(AppStrings.en), 'Profiles');
      expect(AppRoute.profiles.label(AppStrings.pt), 'Perfis');
    });

    test('History sits right after Hardware', () {
      expect(AppRoute.history.path, '/history');
      expect(AppRoute.history.index, AppRoute.hardware.index + 1);
      expect(AppRoute.history.label(AppStrings.en), 'History');
      expect(AppRoute.history.label(AppStrings.pt), 'Histórico');
    });

    test('the Dashboard is the first destination', () {
      expect(AppRoute.values.first, AppRoute.dashboard);
      expect(AppRoute.dashboard.path, '/dashboard');
    });
  });

  group('router', () {
    late Directory tmp;
    late FakeEngine engine;
    late ProviderContainer container;

    setUp(() async {
      tmp = Directory.systemTemp.createTempSync('lumivent-router-');
      engine = FakeEngine();
      container = appContainer(
        await ConfigStore.open(tmp),
        engine,
        FakeAutostart(),
      );
    });

    tearDown(() {
      container.dispose();
      tmp.deleteSync(recursive: true);
    });

    Future<void> pumpApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const WeApp()),
      );
    }

    testWidgets('opens the Dashboard at /dashboard', (tester) async {
      await pumpApp(tester);
      expect(container.read(routerProvider).state.uri.path, '/dashboard');
      expect(find.byType(DashboardView), findsOneWidget);
    });

    testWidgets('the sidebar lists the Dashboard first', (tester) async {
      await pumpApp(tester);
      final labels = [
        for (final route in AppRoute.values)
          if (route != AppRoute.settings) route,
      ];
      final tops = [
        for (final route in labels)
          tester
              .getTopLeft(
                find
                    .descendant(
                      of: find.byType(Sidebar),
                      matching: find.text(route.label(AppStrings.en)),
                    )
                    .first,
              )
              .dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
      expect(labels.first, AppRoute.dashboard);
    });

    testWidgets('the sidebar opens History', (tester) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      await tester.tap(
        find.descendant(
          of: find.byType(Sidebar),
          matching: find.text('History'),
        ),
      );
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/history');
      expect(find.byType(HistoryView), findsOneWidget);
    });

    testWidgets('the sidebar opens Profiles', (tester) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      await tester.tap(
        find.descendant(
          of: find.byType(Sidebar),
          matching: find.text('Profiles'),
        ),
      );
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/profiles');
      expect(find.byType(ProfilesView), findsOneWidget);
    });

    testWidgets('a dashboard card opens its destination', (tester) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      // The sidebar entry is the first match, the dashboard card the last.
      await tester.tap(find.text('Cooling').last);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoute.cooling.path);
      expect(find.byType(FansView), findsOneWidget);

      router.go(AppRoute.dashboard.path);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Storage'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/hardware/storage');
      expect(find.byType(HardwareDetailView), findsOneWidget);
      expect(find.byType(Sidebar), findsOneWidget);
    });

    testWidgets('the CPU, GPU, and memory cards open their component', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);
      final cards = {
        'GPU': '/hardware/gpu',
        'Memory': '/hardware/memory',
        'CPU': '/hardware/cpu',
      };
      for (final MapEntry(:key, :value) in cards.entries) {
        router.go(AppRoute.dashboard.path);
        await tester.pumpAndSettle();
        await tester.tap(
          find
              .descendant(
                of: find.byType(DashboardView),
                matching: find.text(key),
              )
              .first,
        );
        await tester.pumpAndSettle();
        expect(router.state.uri.path, value);
        expect(find.byType(HardwareDetailView), findsOneWidget);
      }
    });

    testWidgets('/hardware lists, a row opens its detail, back returns', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      await tester.tap(find.text('Hardware').first);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/hardware');
      expect(find.byType(HardwareView), findsOneWidget);

      await tester.tap(find.text('Fan hub'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/hardware/fan-hub');
      expect(find.byType(HardwareDetailView), findsOneWidget);

      await tester.tap(find.text('Back to hardware'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/hardware');
      expect(find.byType(HardwareView), findsOneWidget);
    });

    testWidgets('a hardware detail is valid and highlights Hardware', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      router.go('/hardware/gpu');
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/hardware/gpu');
      expect(find.byType(HardwareDetailView), findsOneWidget);
      final selected = tester
          .widgetList<SidebarNavItem>(find.byType(SidebarNavItem))
          .where((item) => item.selected)
          .map((item) => item.route);
      expect(selected, [AppRoute.hardware]);
    });

    testWidgets('an unknown component stays on a not-found state', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      router.go('/hardware/toaster');
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/hardware/toaster');
      expect(find.text('Component not found'), findsOneWidget);
      await tester.tap(find.text('Back to hardware').last);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/hardware');
    });

    testWidgets('/monitoring is gone: it opens the Dashboard', (tester) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      router.go('/monitoring');
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoute.dashboard.path);
      expect(find.byType(DashboardView), findsOneWidget);
    });

    testWidgets('a detail trailing slash is normalized', (tester) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      router.go('/hardware/gpu/');
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/hardware/gpu');
      expect(find.byType(HardwareDetailView), findsOneWidget);
    });

    testWidgets('the sidebar changes the location and the page', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      await tester.tap(find.text('Cooling').first);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoute.cooling.path);
      expect(find.byType(FansView), findsOneWidget);

      await tester.tap(find.text('Settings').first);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoute.settings.path);
      expect(find.byType(SettingsView), findsOneWidget);
    });

    testWidgets('a location change swaps only the page', (tester) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      // Effect previews animate continuously, so a settle would never finish.
      router.go(AppRoute.explore.path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(ExploreView), findsOneWidget);
      expect(find.byType(DashboardView), findsNothing);

      router.go(AppRoute.lighting.path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(LightingView), findsOneWidget);
      expect(find.byType(ExploreView), findsNothing);
    });

    testWidgets('an unknown location opens the Dashboard inside the shell', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      router.go('/made-up');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(router.state.uri.path, AppRoute.dashboard.path);
      expect(find.byType(DashboardView), findsOneWidget);
      expect(find.byType(Sidebar), findsOneWidget);
    });

    testWidgets('a trailing slash is normalized to the route path', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      router.go('${AppRoute.cooling.path}/');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(router.state.uri.path, AppRoute.cooling.path);
      expect(find.byType(FansView), findsOneWidget);
    });

    testWidgets('the dashboard Alerts card opens the Alerts page', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      await tester.tap(
        find.descendant(
          of: find.byType(DashboardView),
          matching: find.text(AppStrings.en.alerts.dashboardTitle),
        ),
      );
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoute.alerts.path);
      expect(find.byType(AlertsView), findsOneWidget);
    });

    testWidgets('an active alert shows a badge and opens its component', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);
      final s = AppStrings.en;

      expect(find.bySemanticsLabel(s.alerts.activeCount(1)), findsNothing);

      engine.emit(
        SsdsUpdated([
          SsdInfo(
            controller: 'nvme0',
            model: 'Drive',
            serial: '1',
            firmware: '1',
            smart: smartLog(percentageUsed: 100),
          ),
        ], DateTime.now()),
      );
      await tester.pump();
      await tester.pump();
      expect(find.bySemanticsLabel(s.alerts.activeCount(1)), findsOneWidget);

      await tester.tap(find.text(AppRoute.alerts.label(s)).first);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoute.alerts.path);
      expect(find.byType(AlertsView), findsOneWidget);
      expect(find.text(s.alerts.ssdHealthBadTitle), findsOneWidget);

      await tester.tap(find.text(s.alerts.open).first);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '${AppRoute.hardware.path}/storage');
      expect(find.byType(HardwareDetailView), findsOneWidget);
    });

    testWidgets('alerts in the cooling and hardware areas open their pages', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);
      final s = AppStrings.en;

      engine.emit(
        SensorsUpdated(
          SensorSample.checked(DateTime(2026), {Metrics.cpuTctl: 55}),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.bySemanticsLabel(s.alerts.activeCount(1)), findsOneWidget);

      await tester.tap(find.text(AppRoute.alerts.label(s)).first);
      await tester.pumpAndSettle();
      expect(find.text(s.alerts.telemetryStalledTitle), findsOneWidget);

      await tester.tap(find.text(s.alerts.open).first);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoute.hardware.path);
      expect(find.byType(HardwareView), findsOneWidget);
    });
  });
}
