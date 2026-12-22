import 'dart:async';

import 'package:lumivent/features/lighting/domain/effects/installed_effect.dart';

import 'fake_effect_library.dart';

/// A library whose listing never finishes.
class PendingEffectLibrary extends FakeEffectLibrary {
  PendingEffectLibrary() : super([]);

  @override
  Future<List<InstalledEffect>> list() =>
      Completer<List<InstalledEffect>>().future;
}
