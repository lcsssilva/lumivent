// Composition root: opens configuration, starts the engine with its modules,
// connects each module's ports to implementations, and prepares the window and tray.
//
// The window calls use window_manager's bridge to nativeapi (`legacy.dart`);
// see `desktop_integration.dart`.
// ignore_for_file: deprecated_member_use
import '../features/alerts/alerts_infrastructure.dart' show AlertsModule;
import '../features/system/system_infrastructure.dart' show SystemModule;
import '../features/preferences/preferences_infrastructure.dart'
    show PreferencesModule;
import '../features/lighting/lighting_infrastructure.dart' show LightingModule;
import '../features/fans/fans_infrastructure.dart' show FansModule;
import '../features/profiles/profiles_infrastructure.dart' show ProfilesModule;

import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/legacy.dart';

import '../core/engine/isolate_engine.dart';
import '../core/engine/simulated_engine.dart';
import '../core/engine/engine_api.dart';
import '../core/persistence/config_store.dart';
import 'backend/backend_mode.dart';
import 'backend/fake_backend.dart';
import 'backend/fake_scenario.dart';
import '../features/alerts/alerts.dart';
import '../features/fans/fans.dart';
import '../features/lighting/lighting.dart';
import '../features/preferences/preferences.dart';
import 'we_app.dart';
import 'desktop/desktop_actions.dart';
import 'desktop/desktop_integration.dart';
import 'desktop/quit_signals.dart';
import 'engine_modules.dart';
import 'engine_init.dart';
import 'fan_ports/fan_ports_notifier.dart';
import 'licenses.dart';
import 'ui_language_binding.dart';

Future<void> bootstrap(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Watched from the start: a signal during startup is held until the window
  // and engine can be shut down in order.
  final quitSignals = QuitSignals();
  try {
    await _start(args, quitSignals);
  } on Object {
    final stopRequested = quitSignals.pending;
    await quitSignals.dispose();
    // Asked to stop while failing to start: do not stay on the failure screen.
    if (stopRequested) exit(0);
    rethrow;
  }
}

Future<void> _start(List<String> args, QuitSignals quitSignals) async {
  await windowManager.ensureInitialized();
  registerBundledLicenses();

  final store = await ConfigStore.open(defaultConfigDir());
  final lighting = LightingModule.repository(store).load();
  final fans = FansModule.repository(store).load();
  // The LED loop starts at the saved FPS, before the main container exists.
  final fps = PreferencesModule.repository(store).load().effectsFps;
  final backendMode = backendModeFromEnvironment();
  final EngineApi engine;
  if (backendMode == BackendMode.fake) {
    final scenario = fakeScenarioByName(
      Platform.environment['LUMIVENT_SCENARIO'],
    );
    stderr.writeln(
      'Lumivent: simulated backend (${scenario.name}); '
      'no hardware is read or controlled',
    );
    engine = FakeBackend(scenario);
  } else {
    engine = await IsolateEngine.spawn(
      buildEngineModules,
      EngineInit(lighting: lighting, lightingFps: fps, fans: fans),
    );
  }

  ProviderContainer? container;
  DesktopIntegration? desktop;
  try {
    container = ProviderContainer(
      overrides: [
        configStoreProvider.overrideWithValue(store),
        engineProvider.overrideWithValue(engine),
        backendModeProvider.overrideWithValue(backendMode),
        ...PreferencesModule.overrides(store),
        ...LightingModule.overrides(store),
        ...FansModule.overrides(store),
        ...ProfilesModule.overrides(store),
        simulatedEngineProvider.overrideWithValue(
          backendMode == BackendMode.fake,
        ),
        ...AlertsModule.overrides(store),
        // The lighting screen shows the group names set on the fans page.
        fanGroupNamesProvider.overrideWith(
          (ref) => [for (final g in ref.watch(fansProvider).groups) g.name],
        ),
        ...SystemModule.overrides(executable: Platform.resolvedExecutable),
        desktopActionsProvider.overrideWith((ref) => desktop!),
        uiLanguageFromPreferences(),
      ],
    );
    // The LED loop follows the FPS preference.
    container.listen(preferencesProvider.select((p) => p.effectsFps), (
      prev,
      fps,
    ) {
      if (prev != fps) engine.send(SetLightingFps(fps));
    });
    // The HTML effect renderer must keep running while the window is hidden and
    // regardless of the visible page (plan §5.5).
    container.listen(htmlEffectRunnerProvider, (_, _) {});
    // The lighting and fan settings follow the fans to another hub port
    // whether or not the window is open.
    container.listen(fanPortsProvider, (_, _) {});
    // Alerts are evaluated and notified while the window is hidden.
    container.listen(alertsProvider, (_, _) {});
    desktop = DesktopIntegration(container, quitSignals: quitSignals);
    await desktop.init(startMinimized: args.contains('--minimized'));
  } on Object {
    // The engine already drives the fans and LEDs: release it before the
    // failure screen, or the hardware keeps running with no way to quit.
    await releaseAfterStartupFailure(
      engine: engine,
      container: container,
      releaseDesktop: desktop?.release,
    );
    rethrow;
  }

  runApp(UncontrolledProviderScope(container: container, child: const WeApp()));
}

/// Undoes what startup acquired after the engine spawned, in reverse order:
/// window/tray hooks, providers (the effect renderer), then the engine, which
/// stops its modules. A cleanup failure is logged and the next step still runs.
@visibleForTesting
Future<void> releaseAfterStartupFailure({
  required EngineApi engine,
  ProviderContainer? container,
  Future<void> Function()? releaseDesktop,
}) async {
  Future<void> cleanupStep(
    String stepName,
    FutureOr<void> Function() run,
  ) async {
    try {
      await run();
    } on Object catch (error, stack) {
      stderr.writeln(
        'Lumivent startup cleanup ($stepName) failed: $error\n$stack',
      );
    }
  }

  if (releaseDesktop != null) await cleanupStep('desktop', releaseDesktop);
  if (container != null) await cleanupStep('providers', container.dispose);
  await cleanupStep('engine', engine.shutdown);
}
