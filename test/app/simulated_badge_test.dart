import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/backend_mode.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/persistence/config_store.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  group('backend mode', () {
    test('only LUMIVENT_BACKEND=fake selects simulated data', () {
      expect(backendModeFromEnvironment({}), BackendMode.isolate);
      expect(
        backendModeFromEnvironment({'LUMIVENT_BACKEND': 'fake'}),
        BackendMode.fake,
      );
      expect(
        backendModeFromEnvironment({'LUMIVENT_BACKEND': 'FAKE'}),
        BackendMode.isolate,
      );
      expect(
        backendModeFromEnvironment({'LUMIVENT_BACKEND': 'isolate'}),
        BackendMode.isolate,
      );
    });
  });

  late Directory tmp;
  late ConfigStore store;
  ProviderContainer? container;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-simulated-');
    store = await ConfigStore.open(tmp);
  });

  tearDown(() {
    container?.dispose();
    tmp.deleteSync(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container!, child: const WeApp()),
    );
  }

  testWidgets('the hardware backend shows no simulated label', (tester) async {
    container = appContainer(store, FakeEngine(), FakeAutostart());
    await pumpApp(tester);
    expect(find.text('Simulated data'), findsNothing);
    expect(find.text('Dados simulados'), findsNothing);
  });

  testWidgets('the simulated backend is labeled in the top bar', (
    tester,
  ) async {
    container = appContainer(
      store,
      FakeEngine(),
      FakeAutostart(),
      overrides: [backendModeProvider.overrideWithValue(BackendMode.fake)],
    );
    await pumpApp(tester);
    expect(find.text('Simulated data'), findsOneWidget);
    expect(find.text('Dados simulados'), findsNothing);
  });
}
