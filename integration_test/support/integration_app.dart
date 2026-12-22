import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/backend_mode.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/engine/engine_api.dart';
import 'package:lumivent/core/engine/simulated_engine.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/application/lighting_notifier.dart';
import 'package:lumivent/features/lighting/lighting.dart' show SetLightingFps;
import 'package:lumivent/features/preferences/preferences.dart';

import '../../test/app/app_container.dart';
import '../../test/app/fake_autostart.dart';

/// A running app with its container, engine, and teardown.
typedef IntegrationApp = ({
  ProviderContainer container,
  EngineApi engine,
  Future<void> Function() stop,
});

/// Pumps the full app over [engine] with fake OS services, so integration
/// flows run without touching hardware.
Future<IntegrationApp> startIntegrationApp(
  WidgetTester tester,
  EngineApi engine, {
  bool simulated = true,
  Size size = const Size(1440, 900),
  List<Override> overrides = const [],
}) async {
  final tmp = Directory.systemTemp.createTempSync('lumivent-it-');
  final store = await ConfigStore.open(tmp);
  final container = appContainer(
    store,
    engine,
    FakeAutostart(),
    overrides: [
      if (simulated) backendModeProvider.overrideWithValue(BackendMode.fake),
      simulatedEngineProvider.overrideWithValue(simulated),
      fanGroupNamesProvider.overrideWith(
        (ref) => [for (final g in ref.watch(fansProvider).groups) g.name],
      ),
      ...overrides,
    ],
  );
  // The composition root forwards FPS preference changes to the engine.
  container.listen(preferencesProvider.select((p) => p.effectsFps), (
    previous,
    fps,
  ) {
    if (previous != fps) engine.send(SetLightingFps(fps));
  });
  // Keep alerts evaluated while the app is open, as the bootstrap does.
  container.listen(alertsProvider, (_, _) {});
  var stopped = false;
  Future<void> stop() async {
    if (stopped) return;
    stopped = true;
    // Each step runs even if the one before it throws, so a failed write never
    // leaves the engine running or the temporary directory behind. The order
    // matters: disposing the container saves a debounced lighting change,
    // which the flush then waits for.
    try {
      container.dispose();
    } finally {
      try {
        await engine.shutdown();
      } finally {
        try {
          await store.flush();
        } finally {
          if (tmp.existsSync()) tmp.deleteSync(recursive: true);
        }
      }
    }
  }

  addTearDown(stop);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const WeApp()),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  return (container: container, engine: engine, stop: stop);
}
