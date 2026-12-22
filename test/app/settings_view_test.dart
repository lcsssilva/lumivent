import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/shell/views/settings_view.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  late Directory tmp;
  late ProviderContainer container;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-settings-view-');
    container = appContainer(
      await ConfigStore.open(tmp),
      FakeEngine(),
      FakeAutostart(),
    );
  });
  tearDown(() {
    container.dispose();
    tmp.deleteSync(recursive: true);
  });

  testWidgets('English smoke test: every card is shown with its data', (
    tester,
  ) async {
    final en = AppStrings.en;
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: AppStringsScope(
          strings: en,
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: const Scaffold(body: SettingsView()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(en.settings.startup), findsOneWidget);
    expect(
      find.text(
        en.settings.systemdUnit(
          '/home/u/.config/systemd/user/lumivent.service',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(en.shell.configuration), findsOneWidget);
    expect(find.text(en.shell.export), findsOneWidget);
    expect(find.text(en.shell.import), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
