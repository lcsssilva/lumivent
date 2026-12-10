import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/navigation/app_route.dart';
import 'package:lumivent/app/navigation/router.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/core/ui/lumivent_colors.dart';
import 'package:lumivent/features/preferences/infrastructure/preferences_codec.dart';
import 'package:lumivent/features/preferences/preferences.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  late Directory tmp;
  late ConfigStore store;
  late ProviderContainer container;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-theme-');
    store = await ConfigStore.open(tmp);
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
  }

  MaterialApp appOf(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp));

  testWidgets('a saved dark theme is applied on start', (tester) async {
    await tester.runAsync(
      () => store.saveSection(
        'preferences',
        encodePreferences(const Preferences(themeMode: AppThemeMode.dark)),
      ),
    );
    container.dispose();
    container = appContainer(store, FakeEngine(), FakeAutostart());
    await pumpApp(tester);

    expect(appOf(tester).themeMode, ThemeMode.dark);
    final context = tester.element(find.byType(Scaffold).first);
    expect(context.colors, LumiventColors.dark);
  });

  testWidgets('the settings switch changes the palette and persists', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(appOf(tester).themeMode, ThemeMode.system);

    container.read(routerProvider).go(AppRoute.settings.path);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(appOf(tester).themeMode, ThemeMode.dark);
    final context = tester.element(find.byType(Scaffold).first);
    expect(context.colors, LumiventColors.dark);

    final saved = await tester.runAsync(
      () async => store.section('preferences'),
    );
    expect(saved?['themeMode'], 'dark');
  });

  testWidgets('the light palette renders the shell', (tester) async {
    await tester.runAsync(
      () => store.saveSection(
        'preferences',
        encodePreferences(const Preferences(themeMode: AppThemeMode.light)),
      ),
    );
    container.dispose();
    container = appContainer(store, FakeEngine(), FakeAutostart());
    await pumpApp(tester);

    final context = tester.element(find.byType(Scaffold).first);
    expect(context.colors, LumiventColors.light);
    expect(Theme.of(context).scaffoldBackgroundColor, LumiventColors.light.bg);
  });
}
