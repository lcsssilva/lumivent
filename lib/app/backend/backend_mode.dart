import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which implementation answers the UI today.
enum BackendMode {
  /// The Dart engine isolate that owns the hardware.
  isolate,

  /// Deterministic simulated data, selected with `LUMIVENT_BACKEND=fake`.
  fake,
}

/// `LUMIVENT_BACKEND=fake` enables the simulated backend. Production never
/// simulates unless the environment explicitly asks for it.
BackendMode backendModeFromEnvironment([Map<String, String>? environment]) {
  final env = environment ?? Platform.environment;
  return env['LUMIVENT_BACKEND'] == 'fake'
      ? BackendMode.fake
      : BackendMode.isolate;
}

/// The mode the app is running in, shown as a badge when simulated.
final backendModeProvider = Provider<BackendMode>((ref) => BackendMode.isolate);
