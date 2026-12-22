// The Profiles page under the shell, with the real repository and store: a
// profile that was not written is never reported as saved, and the shell's
// error message is not hidden by a success message.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/navigation/app_route.dart';
import 'package:lumivent/app/navigation/router.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/profiles/profiles.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  final en = AppStrings.en;
  late Directory tmp;
  late ProviderContainer container;

  setUp(() => tmp = Directory.systemTemp.createTempSync('lumivent-refused-'));
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<void> pumpProfiles(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = (await tester.runAsync(() => ConfigStore.open(tmp)))!;
    container = appContainer(store, FakeEngine(), FakeAutostart());
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const WeApp()),
    );
    container.read(routerProvider).go(AppRoute.profiles.path);
    await tester.pumpAndSettle();
  }

  /// Lets real file operations and their continuations finish.
  Future<void> settleIo(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> save(WidgetTester tester, String name) async {
    await tester.tap(find.text(en.profiles.saveCurrent));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), name);
    await tester.pump();
    await tester.tap(find.text(en.common.save));
    await tester.pumpAndSettle();
    await settleIo(tester);
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox.shrink());

  testWidgets('a save over newer profiles is not reported nor listed', (
    tester,
  ) async {
    final file = File('${tmp.path}/config.json')
      ..writeAsStringSync(
        jsonEncode({
          'version': 1,
          'profiles': {'version': 2, 'profiles': <Object?>[]},
        }),
      );
    final before = file.readAsStringSync();
    await pumpProfiles(tester);

    await save(tester, 'Night');

    expect(find.text(en.common.configNewerSchema), findsOneWidget);
    expect(find.text(en.profiles.saved('Night')), findsNothing);
    expect(find.text('Night'), findsNothing);
    expect(container.read(profilesProvider), isEmpty);
    expect(file.readAsStringSync(), before);
    await close(tester);
  });

  testWidgets('a failed write is not reported as saved', (tester) async {
    // The temporary file of the atomic write cannot be created.
    Directory('${tmp.path}/config.json.tmp').createSync();
    await pumpProfiles(tester);

    await save(tester, 'Night');

    expect(find.text(en.common.configWriteFailed), findsOneWidget);
    expect(find.text(en.profiles.saved('Night')), findsNothing);
    await close(tester);
  });

  testWidgets('a written save is reported', (tester) async {
    await pumpProfiles(tester);

    await save(tester, 'Night');

    expect(find.text(en.profiles.saved('Night')), findsOneWidget);
    await close(tester);
  });

  testWidgets('applying does not hide the notice of a failed write', (
    tester,
  ) async {
    Directory('${tmp.path}/config.json.tmp').createSync();
    await pumpProfiles(tester);
    // Kept in memory: the store writes it with the next successful save.
    await save(tester, 'Night');
    // Past the time of a success message, within that of an error.
    await tester.pump(const Duration(milliseconds: 3500));
    await tester.pumpAndSettle();

    await tester.tap(find.text(en.profiles.apply));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(en.profiles.apply),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(en.common.configWriteFailed), findsOneWidget);
    await close(tester);
  });
}
