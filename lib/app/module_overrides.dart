// The feature modules wired for one backend mode. The simulated backend keeps
// away from the user's setup: it has its own configuration directory, effect
// library, and an autostart that changes nothing.
import 'dart:io';

import 'package:flutter_riverpod/misc.dart' show Override;

import '../core/persistence/config_store.dart';
import '../features/alerts/alerts_infrastructure.dart' show AlertsModule;
import '../features/fans/fans_infrastructure.dart' show FansModule;
import '../features/lighting/lighting_infrastructure.dart' show LightingModule;
import '../features/preferences/preferences_infrastructure.dart'
    show PreferencesModule;
import '../features/profiles/profiles_infrastructure.dart' show ProfilesModule;
import '../features/system/system_infrastructure.dart' show SystemModule;
import 'backend/backend_mode.dart';

/// Configuration directory of [mode]: simulated data is written next to the
/// real configuration, never over it.
Directory configDirFor(BackendMode mode, [Map<String, String>? env]) {
  final real = defaultConfigDir(env);
  return mode == BackendMode.fake ? Directory('${real.path}-simulated') : real;
}

/// Overrides of every feature module over [store].
List<Override> moduleOverrides(
  ConfigStore store, {
  required BackendMode mode,
  required String executable,
}) {
  final simulated = mode == BackendMode.fake;
  return [
    ...PreferencesModule.overrides(store),
    ...LightingModule.overrides(
      store,
      // Thumbnails are saved as effects run, so the library is separate too.
      effectsDir: simulated ? Directory('${store.dir.path}/effects') : null,
    ),
    ...FansModule.overrides(store),
    ...ProfilesModule.overrides(store),
    ...AlertsModule.overrides(store),
    ...SystemModule.overrides(executable: executable, simulated: simulated),
  ];
}
