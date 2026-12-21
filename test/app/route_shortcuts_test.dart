import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lumivent/app/navigation/app_route.dart';
import 'package:lumivent/app/navigation/route_shortcuts.dart';
import 'package:lumivent/app/navigation/router.dart';
import 'package:lumivent/app/shell/views/settings_view.dart';
import 'package:lumivent/app/shell/widgets/sidebar_nav_item.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  group('route shortcut map', () {
    test('Ctrl+1..9 cover the first nine destinations, Settings is Ctrl+,', () {
      expect(numberedRoutes, [
        AppRoute.dashboard,
        AppRoute.hardware,
        AppRoute.history,
        AppRoute.lighting,
        AppRoute.cooling,
        AppRoute.profiles,
        AppRoute.alerts,
        AppRoute.diagnostics,
        AppRoute.explore,
      ]);
      expect(shortcutLabelOf(AppRoute.dashboard), 'Ctrl+1');
      expect(shortcutLabelOf(AppRoute.explore), 'Ctrl+9');
      expect(shortcutLabelOf(AppRoute.settings), 'Ctrl+,');
    });

    test('every destination has exactly one distinct shortcut', () {
      final labels = [for (final r in AppRoute.values) shortcutLabelOf(r)];
      expect(labels.whereType<String>().toSet(), hasLength(labels.length));
      expect(routeShortcuts, hasLength(AppRoute.values.length));
      expect(routeShortcuts.values.toSet(), AppRoute.values.toSet());
    });

    test('only a hardware detail path has a list to go back to', () {
      expect(AppRoute.listOf('/hardware/gpu'), AppRoute.hardware);
      expect(AppRoute.listOf('/hardware/gpu/'), AppRoute.hardware);
      expect(AppRoute.listOf('/hardware'), isNull);
      expect(AppRoute.listOf('/lighting'), isNull);
    });
  });

  group('in the app', () {
    late Directory tmp;
    late ProviderContainer container;

    setUp(() async {
      tmp = Directory.systemTemp.createTempSync('lumivent-shortcuts-');
      final store = await ConfigStore.open(tmp);
      container = appContainer(store, FakeEngine(), FakeAutostart());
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
      await tester.pump();
    }

    String location() => container.read(routerProvider).state.uri.path;

    Future<void> chord(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    Future<void> altLeft(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();
    }

    testWidgets('Ctrl+digit and Ctrl+comma open their destination', (
      tester,
    ) async {
      await pumpApp(tester);
      for (final route in AppRoute.values) {
        // Start from a different page so the shortcut has to navigate.
        container
            .read(routerProvider)
            .go(
              route == AppRoute.history
                  ? AppRoute.profiles.path
                  : AppRoute.history.path,
            );
        await tester.pump();
        final key = route == AppRoute.settings
            ? LogicalKeyboardKey.comma
            : LogicalKeyboardKey.findKeyByKeyId(
                LogicalKeyboardKey.digit1.keyId + numberedRoutes.indexOf(route),
              )!;
        await chord(tester, key);
        expect(location(), route.path, reason: route.name);
      }
      await chord(tester, LogicalKeyboardKey.digit5);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(FansView), findsOneWidget);
      await chord(tester, LogicalKeyboardKey.comma);
      expect(find.byType(SettingsView), findsOneWidget);
    });

    testWidgets('Alt+Left leaves a detail page and ignores list pages', (
      tester,
    ) async {
      await pumpApp(tester);
      container.read(routerProvider).go('/hardware/cpu');
      await tester.pump();
      expect(location(), '/hardware/cpu');
      await altLeft(tester);
      expect(location(), AppRoute.hardware.path);

      await altLeft(tester);
      expect(location(), AppRoute.hardware.path);
      container.read(routerProvider).go(AppRoute.lighting.path);
      await tester.pump();
      await altLeft(tester);
      expect(location(), AppRoute.lighting.path);
    });

    testWidgets('shortcuts do not navigate behind a dialog and typing works', (
      tester,
    ) async {
      await pumpApp(tester);
      final field = TextEditingController();
      addTearDown(field.dispose);
      showDialog<void>(
        context: tester.element(find.byType(SidebarNavItem).first),
        builder: (_) => AlertDialog(
          content: EditableText(
            controller: field,
            focusNode: FocusNode(),
            autofocus: true,
            style: const TextStyle(),
            cursorColor: const Color(0xFF000000),
            backgroundCursorColor: const Color(0xFF000000),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);

      await chord(tester, LogicalKeyboardKey.digit4);
      await chord(tester, LogicalKeyboardKey.comma);
      await altLeft(tester);
      expect(location(), AppRoute.dashboard.path);
      expect(field.text, isEmpty, reason: 'Ctrl+digit inserts no character');

      await tester.enterText(find.byType(EditableText), 'Gaming 4');
      expect(field.text, 'Gaming 4');
    });

    testWidgets('Ctrl+digit in a text field on a page does not type', (
      tester,
    ) async {
      await pumpApp(tester);
      container.read(routerProvider).go(AppRoute.explore.path);
      await tester.pump(const Duration(milliseconds: 100));
      final search = find.byType(EditableText);
      expect(search, findsWidgets);
      await tester.tap(search.first);
      await tester.pump();
      await tester.enterText(search.first, 'abc');
      final text = tester.widget<EditableText>(search.first).controller;
      await chord(tester, LogicalKeyboardKey.digit2);
      expect(text.text, 'abc');
    });

    testWidgets('the sidebar tooltip names the shortcut, in both languages', (
      tester,
    ) async {
      await pumpApp(tester);
      final tooltips = tester
          .widgetList<Tooltip>(
            find.descendant(
              of: find.byType(SidebarNavItem),
              matching: find.byType(Tooltip),
            ),
          )
          .map((t) => t.message)
          .toList();
      expect(tooltips, contains('Dashboard (Ctrl+1)'));
      expect(tooltips, contains('Settings (Ctrl+,)'));
      expect(
        AppStrings.pt.shell.routeShortcutTooltip('Painel', 'Ctrl+1'),
        'Painel (Ctrl+1)',
      );
    });

    testWidgets('Tab walks the sidebar in order and Enter opens the item', (
      tester,
    ) async {
      await pumpApp(tester);
      final order = <AppRoute>[];
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focused = FocusManager.instance.primaryFocus!.context!;
        final item = focused.findAncestorWidgetOfExactType<SidebarNavItem>();
        expect(item, isNotNull, reason: 'Tab $i is in the sidebar');
        order.add(item!.route);
      }
      expect(order, [
        AppRoute.dashboard,
        AppRoute.hardware,
        AppRoute.history,
        AppRoute.lighting,
      ]);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(location(), AppRoute.lighting.path);
    });

    testWidgets('after the sidebar, Tab reaches the top bar, then the page', (
      tester,
    ) async {
      await pumpApp(tester);
      // 9 destinations + Settings in the sidebar.
      for (var i = 0; i < 10; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      var focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        focused.findAncestorWidgetOfExactType<SidebarNavItem>()?.route,
        AppRoute.settings,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      focused = FocusManager.instance.primaryFocus!.context!;
      expect(focused.findAncestorWidgetOfExactType<SidebarNavItem>(), isNull);
      expect(
        GoRouterState.of(focused).uri.path,
        AppRoute.dashboard.path,
        reason: 'focus is still inside the shell',
      );
      expect(
        focused.findAncestorWidgetOfExactType<IconButton>() ??
            focused.findAncestorWidgetOfExactType<InkWell>(),
        isNotNull,
        reason: 'the top bar controls come right after the sidebar',
      );
    });

    testWidgets('Enter and Space activate a focused control', (tester) async {
      await pumpApp(tester);
      final toggle = find.byType(ArgbToggle);
      expect(toggle, findsOneWidget);
      final node = Focus.of(
        tester.element(
          find.descendant(of: toggle, matching: find.byType(Icon)).first,
        ),
      );
      node.requestFocus();
      await tester.pump();
      expect(container.read(lightingProvider).argbOff, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(container.read(lightingProvider).argbOff, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(container.read(lightingProvider).argbOff, isFalse);
    });
  });
}
