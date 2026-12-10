import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/navigation/app_route.dart';
import 'package:lumivent/app/navigation/router.dart';
import 'package:lumivent/app/shell/views/settings_view.dart';
import 'package:lumivent/app/shell/widgets/sidebar.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/explore/explore.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../fake_engine.dart';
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

    test('an unknown location opens Monitoring', () {
      expect(AppRoute.fromLocation('/made-up'), AppRoute.monitoring);
      expect(AppRoute.fromLocation(''), AppRoute.monitoring);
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

    testWidgets('opens Monitoring at /monitoring', (tester) async {
      await pumpApp(tester);
      expect(container.read(routerProvider).state.uri.path, '/monitoring');
      expect(find.byType(MonitoringView), findsOneWidget);
    });

    testWidgets('the sidebar changes the location and the page', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      await tester.tap(find.text('Fans'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, AppRoute.fans.path);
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
      expect(find.byType(MonitoringView), findsNothing);

      router.go(AppRoute.lighting.path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(LightingView), findsOneWidget);
      expect(find.byType(ExploreView), findsNothing);
    });

    testWidgets('an unknown location opens Monitoring inside the shell', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      router.go('/made-up');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(router.state.uri.path, AppRoute.monitoring.path);
      expect(find.byType(MonitoringView), findsOneWidget);
      expect(find.byType(Sidebar), findsOneWidget);
    });

    testWidgets('a trailing slash is normalized to the route path', (
      tester,
    ) async {
      await pumpApp(tester);
      final router = container.read(routerProvider);

      router.go('${AppRoute.fans.path}/');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(router.state.uri.path, AppRoute.fans.path);
      expect(find.byType(FansView), findsOneWidget);
    });
  });
}
