// Composition root: opens configuration, starts the engine with its modules,
// connects each module's ports to implementations, and prepares the window and tray.
//
// The window calls use window_manager's bridge to nativeapi (`legacy.dart`);
// see `desktop_integration.dart`.
// ignore_for_file: deprecated_member_use
import '../features/fans/fans_infrastructure.dart' show FansModule;
import '../features/lighting/lighting_infrastructure.dart' show LightingModule;
import '../features/preferences/preferences_infrastructure.dart'
    show PreferencesModule;

import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/legacy.dart';

import '../core/engine/isolate_engine.dart';
import '../core/engine/engine_provider.dart';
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
import 'module_overrides.dart';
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

  final backendMode = backendModeFromEnvironment();
  final store = await ConfigStore.open(configDirFor(backendMode));
  final lighting = LightingModule.repository(store).load();
  final fans = FansModule.repository(store).load();
  // The LED loop starts at the saved FPS, before the main container exists.
  final fps = PreferencesModule.repository(store).load().effectsFps;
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
        ...moduleOverrides(
          store,
          mode: backendMode,
          executable: Platform.resolvedExecutable,
        ),
        simulatedEngineProvider.overrideWithValue(
          backendMode == BackendMode.fake,
        ),
        // The lighting screen shows the group names set on the fans page.
        fanGroupNamesProvider.overrideWith(
          (ref) => [for (final g in ref.watch(fansProvider).groups) g.name],
        ),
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
      signals: quitSignals,
    );
    rethrow;
  }

  runApp(UncontrolledProviderScope(container: container, child: const WeApp()));
}

/// Longest each cleanup step after a failed startup may take. The engine gives
/// up on its modules after 3 seconds.
const _engineCleanupTimeout = Duration(seconds: 4);
const _cleanupTimeout = Duration(seconds: 2);

/// Undoes what startup acquired after the engine spawned. The engine goes
/// first, so the fans get their exit duty whatever happens to the desktop
/// (D-Bus may not answer); then providers, then the window and tray hooks.
/// Every step is bounded, and a failure is logged while the next one still
/// runs. [signals] are held meanwhile and released by the caller, last.
@visibleForTesting
Future<void> releaseAfterStartupFailure({
  required EngineApi engine,
  ProviderContainer? container,
  Future<void> Function()? releaseDesktop,
  QuitSignals? signals,
}) async {
  signals?.hold();

  Future<void> cleanupStep(
    String stepName,
    FutureOr<void> Function() run, {
    Duration timeout = _cleanupTimeout,
  }) async {
    try {
      await Future.sync(run).timeout(timeout);
    } on Object catch (error, stack) {
      stderr.writeln(
        'Lumivent startup cleanup ($stepName) failed: $error\n$stack',
      );
    }
  }

  await cleanupStep('engine', engine.shutdown, timeout: _engineCleanupTimeout);
  if (container != null) await cleanupStep('providers', container.dispose);
  if (releaseDesktop != null) await cleanupStep('desktop', releaseDesktop);
}
