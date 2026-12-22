import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/shell/widgets/config_transfer_card.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/persistence/config_write_failure.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';
import '../support/fake_file_picker.dart';
import '../support/memory_platform_file.dart';

void main() {
  final pt = AppStrings.pt;
  late FakeFilePicker picker;
  late FilePickerPlatform original;
  late List<String> imported;

  setUp(() {
    original = FilePickerPlatform.instance;
    picker = FakeFilePicker();
    FilePickerPlatform.instance = picker;
    imported = [];
  });
  tearDown(() => FilePickerPlatform.instance = original);

  Future<void> pump(
    WidgetTester tester, {
    Future<String> Function(String text)? onImport,
  }) async {
    await tester.pumpWidget(
      withPortuguese(
        MaterialApp(
          theme: buildTheme(Brightness.dark),
          home: Scaffold(
            body: ConfigTransferCard(
              exportConfiguration: () => '{"preferences":{}}',
              importConfiguration: (file, {required strings}) async {
                final text = await utf8.decodeStream(file);
                imported.add(text);
                return onImport?.call(text) ?? '/backup/config.before-import';
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> tapAndSettle(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  /// Picks a file and answers the confirmation.
  Future<void> importAndConfirm(WidgetTester tester) async {
    await tapAndSettle(tester, pt.shell.import);
    await tapAndSettle(tester, pt.shell.importConfirmAction);
  }

  testWidgets('import asks first and does nothing when canceled', (
    tester,
  ) async {
    picker.file = MemoryPlatformFile(utf8.encode('{"fans":{}}'));
    await pump(tester);
    await tapAndSettle(tester, pt.shell.import);

    expect(find.text(pt.shell.importConfirmTitle), findsOneWidget);
    expect(find.text(pt.shell.importConfirmBody), findsOneWidget);
    expect(imported, isEmpty);

    await tapAndSettle(tester, pt.common.cancel);
    expect(imported, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('export saves the configuration and says where', (tester) async {
    picker.saveTarget = Uri.file('/home/u/lumivent-config.json');
    await pump(tester);
    await tapAndSettle(tester, pt.shell.export);

    expect(utf8.decode(picker.savedBytes!), '{"preferences":{}}');
    expect(
      find.text(pt.shell.exportedTo('/home/u/lumivent-config.json')),
      findsOneWidget,
    );
  });

  testWidgets('a canceled export or import reports nothing', (tester) async {
    await pump(tester);
    await tapAndSettle(tester, pt.shell.export);
    await tapAndSettle(tester, pt.shell.import);

    expect(imported, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('import hands over the file and names the backup', (
    tester,
  ) async {
    picker.file = MemoryPlatformFile(utf8.encode('{"fans":{}}'));
    await pump(tester);
    await importAndConfirm(tester);

    expect(imported, ['{"fans":{}}']);
    expect(
      find.text(pt.shell.importedBackupAt('/backup/config.before-import')),
      findsOneWidget,
    );
  });

  testWidgets('a rejected file shows its message', (tester) async {
    picker.file = MemoryPlatformFile(const [1]);
    await pump(
      tester,
      onImport: (_) => throw FormatException(pt.shell.notAppConfig),
    );
    await importAndConfirm(tester);

    expect(find.text(pt.shell.notAppConfig), findsOneWidget);
  });

  testWidgets('another failure is reported with its detail', (tester) async {
    picker.file = MemoryPlatformFile(const [1]);
    await pump(tester, onImport: (_) => throw StateError('disk'));
    await importAndConfirm(tester);

    expect(find.text(pt.shell.failed('Bad state: disk')), findsOneWidget);
  });

  testWidgets('a write failure is left to the shell notification', (
    tester,
  ) async {
    picker.file = MemoryPlatformFile(const [1]);
    await pump(
      tester,
      onImport: (_) => throw ConfigWriteFailure(
        section: 'configuration',
        cause: 'read-only',
        stackTrace: StackTrace.current,
      ),
    );
    await importAndConfirm(tester);

    expect(imported, hasLength(1));
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('both buttons are off while an import runs', (tester) async {
    final done = Completer<String>();
    picker.file = MemoryPlatformFile(const [1]);
    await pump(tester, onImport: (_) => done.future);
    await tapAndSettle(tester, pt.shell.import);
    await tester.tap(find.text(pt.shell.importConfirmAction));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    for (final button in tester.widgetList<OutlinedButton>(
      find.byType(OutlinedButton),
    )) {
      expect(button.onPressed, isNull);
    }

    done.complete('/backup');
    await tester.pumpAndSettle();
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton).last).onPressed,
      isNotNull,
    );
  });
}
