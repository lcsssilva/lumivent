import 'dart:io';

import 'package:lumivent/features/alerts/alerts_infrastructure.dart'
    show AlertsModule;
import 'package:lumivent/features/preferences/preferences_infrastructure.dart'
    show PreferencesModule;
import 'package:lumivent/features/lighting/lighting_infrastructure.dart'
    show LightingModule;
import 'package:lumivent/features/fans/fans_infrastructure.dart'
    show FansModule;
import 'package:lumivent/features/profiles/profiles_infrastructure.dart'
    show ProfilesModule;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:lumivent/app/desktop/desktop_actions.dart';
import 'package:lumivent/app/ui_language_binding.dart';
import 'package:lumivent/core/engine/engine_api.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/lighting/domain/effects/effect_library.dart';
import 'package:lumivent/features/system/system.dart';

import '../support/recording_desktop_notifier.dart';
import 'fake_autostart.dart';
import 'fake_desktop.dart';
import 'no_diagnostics.dart';

/// A container wired like the app, with fakes for the engine and the OS.
ProviderContainer appContainer(
  ConfigStore store,
  EngineApi engine,
  FakeAutostart autostart, {
  List<Override> overrides = const [],
  DesktopActions Function()? desktop,
  EffectLibrary? effectLibrary,
  EnvironmentDiagnostics? diagnostics,
}) => ProviderContainer(
  overrides: [
    engineProvider.overrideWithValue(engine),
    configStoreProvider.overrideWithValue(store),
    ...PreferencesModule.overrides(store),
    // Never the effect library of the user running the tests.
    ...LightingModule.overrides(
      store,
      effectsDir: Directory('${store.dir.path}/effects'),
      library: effectLibrary,
    ),
    ...FansModule.overrides(store),
    ...ProfilesModule.overrides(store),
    ...AlertsModule.overrides(store, notifier: RecordingDesktopNotifier()),
    uiLanguageFromPreferences(),
    autostartServiceProvider.overrideWithValue(autostart),
    environmentDiagnosticsProvider.overrideWithValue(
      diagnostics ?? NoDiagnostics(),
    ),
    desktopActionsProvider.overrideWith(
      (ref) => desktop?.call() ?? FakeDesktop(),
    ),
    // Caller overrides win, so a test can replace the engine or the backend.
    ...overrides,
  ],
);
