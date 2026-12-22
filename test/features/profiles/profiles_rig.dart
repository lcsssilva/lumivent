import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/profiles.dart';

import '../../fake_engine.dart';
import '../explore/fake_effect_library.dart';
import '../../support/memory_lighting_repository.dart';
import '../fans/memory_fans_repository.dart';
import 'memory_profiles_repository.dart';

typedef ProfilesRig = ({
  ProviderContainer container,
  FakeEngine engine,
  MemoryProfilesRepository profiles,
  MemoryFansRepository fans,
  MemoryLightingRepository lighting,
});

/// A container with in-memory repositories for the profiles, fans, and
/// lighting, and a fake engine, disposed when the test ends.
ProfilesRig profilesRig([
  List<Profile> saved = const [],
  List<InstalledEffect> effects = const [],
]) {
  final engine = FakeEngine();
  final fans = MemoryFansRepository();
  final lighting = MemoryLightingRepository();
  final profiles = MemoryProfilesRepository(saved);
  final container = ProviderContainer(
    overrides: [
      engineProvider.overrideWithValue(engine),
      effectLibraryProvider.overrideWithValue(FakeEffectLibrary([...effects])),
      fansRepositoryProvider.overrideWithValue(fans),
      lightingRepositoryProvider.overrideWithValue(lighting),
      profilesRepositoryProvider.overrideWithValue(profiles),
      profilesClockProvider.overrideWithValue(
        () => DateTime(2026, 12, 20, 9, 5),
      ),
    ],
  );
  addTearDown(container.dispose);
  return (
    container: container,
    engine: engine,
    profiles: profiles,
    fans: fans,
    lighting: lighting,
  );
}
