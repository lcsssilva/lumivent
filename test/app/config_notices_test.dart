// What the shell tells the user about the configuration file.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/core/persistence/newer_section_schema.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('lumivent-notice-'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<ProviderContainer> pumpApp(
    WidgetTester tester,
    ConfigStore store,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = appContainer(store, FakeEngine(), FakeAutostart());
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const WeApp()),
    );
    await tester.pump();
    return container;
  }

  testWidgets('a recovered configuration is announced with its backup', (
    tester,
  ) async {
    File('${tmp.path}/config.json').writeAsStringSync('not json');
    final store = (await tester.runAsync(() => ConfigStore.open(tmp)))!;

    await pumpApp(tester, store);
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text(
        AppStrings.en.common.configRecovered('${tmp.path}/config.json.bad'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a save refused over newer data says why', (tester) async {
    final store = (await tester.runAsync(() => ConfigStore.open(tmp)))!;
    await pumpApp(tester, store);

    store
        .refuseSave('profiles', const NewerSectionSchema())
        .catchError((Object _) {});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(AppStrings.en.common.configNewerSchema), findsOneWidget);
    expect(find.text(AppStrings.en.common.configWriteFailed), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
