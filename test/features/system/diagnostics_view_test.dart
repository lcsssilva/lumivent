import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/system/system.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/app_harness.dart';
import 'diagnostics_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    AppStrings? strings,
    bool simulated = false,
    bool scanned = true,
  }) async {
    tester.view.physicalSize = const Size(1300, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    engine = FakeEngine();
    container = diagnosticsContainer(engine, simulated: simulated);
    addTearDown(container.dispose);
    final view = MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: const Scaffold(body: DiagnosticsView()),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: strings == null
            ? withPortuguese(view)
            : AppStringsScope(strings: strings, child: view),
      ),
    );
    if (scanned) engine.emit(DevicesChanged(diagnosticsSnapshot));
    await tester.pump();
  }

  testWidgets('before the first scan the device card is detecting', (
    tester,
  ) async {
    final pt = AppStrings.pt;
    await pump(tester, scanned: false);
    expect(find.text(pt.devices.detectingDevices), findsOneWidget);
    expect(find.text('Kingston Fury DDR5'), findsNothing);
    expect(find.text(pt.system.engineChecks), findsOneWidget);
  });

  testWidgets('English smoke test: every section is shown', (tester) async {
    final en = AppStrings.en;
    await pump(tester, strings: en);
    expect(find.text(en.system.backendTitle), findsOneWidget);
    expect(find.text(en.system.realHardware), findsOneWidget);
    expect(find.text(en.system.telemetryWaiting), findsOneWidget);
    expect(find.text(en.system.telemetryLive), findsNothing);
    expect(find.text(en.devices.devices), findsOneWidget);
    expect(find.text('Kingston Fury DDR5'), findsOneWidget);
    expect(find.text(en.system.permissionsAndDrivers), findsOneWidget);
    expect(find.text(en.system.engineChecks), findsOneWidget);
    expect(find.text(en.system.copyReport), findsOneWidget);
  });

  testWidgets('shows the simulated data wording in Portuguese', (tester) async {
    final pt = AppStrings.pt;
    await pump(tester, simulated: true);
    expect(find.text(pt.shell.simulatedData), findsOneWidget);
    expect(find.text(pt.system.realHardware), findsNothing);
    expect(find.text(pt.system.permissionsAndDrivers), findsOneWidget);
    expect(find.text('Sem permissão'), findsOneWidget);
  });

  testWidgets('detect again asks the engine for a scan', (tester) async {
    await pump(tester);
    await tester.tap(find.text(AppStrings.pt.devices.detectAgain));
    expect(engine.sent.whereType<RescanDevices>(), hasLength(1));
  });

  testWidgets('copy puts the report in the clipboard and says so', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final pt = AppStrings.pt;
    await pump(tester);

    await tester.tap(find.text(pt.system.copyReport));
    await tester.pump();
    await tester.pump();

    expect(copied, contains(pt.system.reportTitle));
    expect(copied, contains('Kingston Fury DDR5'));
    expect(find.text(pt.system.reportCopied), findsOneWidget);
  });
}
