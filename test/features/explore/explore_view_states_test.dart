import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/explore/presentation/explore_labels.dart';
import 'package:lumivent/features/explore/presentation/views/explore_view.dart';
import 'package:lumivent/features/lighting/domain/effect_import/effect_importer.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/fake_file_picker.dart';
import '../../support/memory_lighting_repository.dart';
import 'explore_fixtures.dart';
import 'failing_effect_importer.dart';
import 'failing_effect_library.dart';
import 'fake_effect_library.dart';
import 'no_effect_importer.dart';
import 'pending_effect_library.dart';
import 'reporting_effect_importer.dart';

void main() {
  final pt = AppStrings.pt;
  late FakeFilePicker picker;
  late FilePickerPlatform original;

  setUp(() {
    original = FilePickerPlatform.instance;
    picker = FakeFilePicker();
    FilePickerPlatform.instance = picker;
  });
  tearDown(() => FilePickerPlatform.instance = original);

  Future<void> pump(
    WidgetTester tester,
    FakeEffectLibrary library, {
    EffectImporter? importer,
    AppStrings? strings,
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      // A failed listing stays failed until the user asks to retry.
      retry: (_, _) => null,
      overrides: [
        engineProvider.overrideWithValue(FakeEngine()),
        lightingRepositoryProvider.overrideWithValue(
          MemoryLightingRepository(),
        ),
        effectLibraryProvider.overrideWithValue(library),
        effectImporterProvider.overrideWithValue(
          importer ?? NoEffectImporter(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: AppStringsScope(
          strings: strings ?? pt,
          child: MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: const Scaffold(body: ExploreView()),
          ),
        ),
      ),
    );
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }

  FakeEffectLibrary oneEffect() =>
      FakeEffectLibrary([installedEffect('rain', 'Rain')]);

  testWidgets('loading shows a progress indicator', (tester) async {
    await pump(tester, PendingEffectLibrary(), settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(pt.explore.noEffectsTitle), findsNothing);
  });

  for (final strings in [AppStrings.pt, AppStrings.en]) {
    testWidgets('an empty library shows where effects are kept '
        '(${strings.explore.noEffectsTitle})', (tester) async {
      final library = FakeEffectLibrary(
        [],
        location: '/data/xdg/lumivent/effects',
      );
      await pump(tester, library, strings: strings);
      expect(find.text(strings.explore.noEffectsTitle), findsOneWidget);
      expect(find.textContaining(library.location), findsOneWidget);
    });
  }

  testWidgets('a search without results says nothing matches', (tester) async {
    await pump(tester, oneEffect());
    await tester.enterText(find.byKey(const Key('explore-search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(pt.explore.noMatch), findsOneWidget);
    expect(find.text(pt.explore.noEffectsTitle), findsNothing);
  });

  testWidgets('an unreadable library can be retried', (tester) async {
    final library = FailingEffectLibrary([
      installedEffect('rain', 'Rain'),
    ], failList: true);
    await pump(tester, library);
    expect(find.text(pt.explore.libraryReadFailed), findsOneWidget);
    expect(find.textContaining('unreadable folder'), findsOneWidget);

    library.failList = false;
    await tester.tap(find.text(pt.common.retry));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('effect-card-rain')), findsOneWidget);
  });

  testWidgets('a failed removal is reported and the effect stays', (
    tester,
  ) async {
    await pump(
      tester,
      FailingEffectLibrary([installedEffect('rain', 'Rain')], failRemove: true),
    );
    await tester.tap(find.byKey(const ValueKey('remove-rain')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, pt.common.remove));
    await tester.pumpAndSettle();

    expect(
      find.text(pt.explore.removeFailed('Bad state: locked')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('effect-card-rain')), findsOneWidget);
  });

  testWidgets('importing a folder reports the totals', (tester) async {
    final importer = ReportingEffectImporter(ImportReport(imported: 2));
    picker.directory = '/effects';
    await pump(tester, oneEffect(), importer: importer);
    await tester.tap(find.byKey(const Key('import-folder')));
    await tester.pumpAndSettle();

    expect(importer.requested, ['/effects']);
    final summary = pt.explore.importSummary(
      imported: 2,
      replaced: 0,
      skipped: 0,
      paidSkipped: 0,
      errors: 0,
    );
    expect(find.text(pt.explore.importDone(summary)), findsOneWidget);
  });

  testWidgets('import issues are counted and the first one is named', (
    tester,
  ) async {
    final issue = ImportIssue(ImportIssueKind.values.first, path: 'bad.zip');
    picker.directory = '/windows';
    await pump(
      tester,
      oneEffect(),
      importer: ReportingEffectImporter(ImportReport(issues: [issue])),
    );
    await tester.tap(find.byKey(const Key('import-windows-cache')));
    await tester.pumpAndSettle();

    final summary = pt.explore.importSummary(
      imported: 0,
      replaced: 0,
      skipped: 0,
      paidSkipped: 0,
      errors: 1,
    );
    expect(
      find.text(
        pt.explore.importDoneWithError(
          summary,
          formatImportIssue(pt.explore, issue),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a failed import is reported', (tester) async {
    picker.directory = '/effects';
    await pump(
      tester,
      oneEffect(),
      importer: FailingEffectImporter(StateError('disk full')),
    );
    await tester.tap(find.byKey(const Key('import-folder')));
    await tester.pumpAndSettle();

    expect(
      find.text(pt.explore.importFailed('Bad state: disk full')),
      findsOneWidget,
    );
  });

  testWidgets('a canceled folder dialog imports nothing', (tester) async {
    final importer = ReportingEffectImporter(ImportReport());
    await pump(tester, oneEffect(), importer: importer);
    await tester.tap(find.byKey(const Key('import-folder')));
    await tester.pumpAndSettle();

    expect(importer.requested, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('English smoke test', (tester) async {
    final en = AppStrings.en;
    await pump(tester, oneEffect(), strings: en);
    expect(find.text(en.explore.importEffect), findsOneWidget);
    expect(find.byKey(const ValueKey('effect-card-rain')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
