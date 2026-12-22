// Removing an installed effect leaves profiles pointing at it: applying one
// must not persist an effect that is not there.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/profiles.dart';

import '../../fake_engine.dart';
import '../../support/memory_lighting_repository.dart';
import '../explore/explore_fixtures.dart';
import '../fans/memory_fans_repository.dart';
import 'gated_effect_library.dart';
import 'memory_profiles_repository.dart';
import 'profiles_rig.dart';

Profile _profile(String effectId) => Profile(
  id: 'p',
  name: 'P',
  savedAt: DateTime.utc(2026, 12, 20),
  fans: FansConfig.defaults(),
  lighting: LightingConfig(brightness: .3, effectId: effectId),
);

void main() {
  test('a removed effect is replaced by the default one', () async {
    final rig = profilesRig([_profile(htmlEffectId('gone'))]);

    final replaced = await rig.container
        .read(profilesProvider.notifier)
        .apply('p');

    expect(replaced, isTrue);
    final lighting = rig.container.read(lightingProvider);
    expect(lighting.effectId, defaultEffectId);
    expect(lighting.brightness, .3);
    expect(rig.lighting.config.effectId, defaultEffectId);
  });

  test('an installed effect is applied as saved', () async {
    final rig = profilesRig(
      [_profile(htmlEffectId('here'))],
      [installedEffect('here', 'Here')],
    );

    final replaced = await rig.container
        .read(profilesProvider.notifier)
        .apply('p');

    expect(replaced, isFalse);
    expect(rig.container.read(lightingProvider).effectId, 'html:here');
  });

  group('while the effect library is read', () {
    late GatedEffectLibrary library;
    late ProviderContainer container;

    setUp(() {
      library = GatedEffectLibrary();
      container = ProviderContainer(
        overrides: [
          engineProvider.overrideWithValue(FakeEngine()),
          effectLibraryProvider.overrideWithValue(library),
          fansRepositoryProvider.overrideWithValue(MemoryFansRepository()),
          lightingRepositoryProvider.overrideWithValue(
            MemoryLightingRepository(),
          ),
          profilesRepositoryProvider.overrideWithValue(
            MemoryProfilesRepository([
              _profile(htmlEffectId('gone')).copyWith(
                fans: FansConfig.defaults().replaced(
                  FansConfig.defaults()[2].copyWith(
                    preset: FanPreset.fixed,
                    fixedPercent: 75,
                  ),
                ),
              ),
            ]),
          ),
        ],
      );
      addTearDown(container.dispose);
    });

    test('a port move is applied to the right fans', () async {
      final notifier = container.read(profilesProvider.notifier);
      final applying = notifier.apply('p');

      notifier.portMoved(2, 0);
      library.answer.complete(null);
      await applying;

      final fans = container.read(fansProvider);
      expect(fans[0].fixedPercent, 75);
      expect(fans[0].preset, FanPreset.fixed);
      expect(fans[2].preset, FanPreset.standard);
    });

    test('a deleted profile is not applied', () async {
      final notifier = container.read(profilesProvider.notifier);
      final applying = notifier.apply('p');

      notifier.delete('p');
      library.answer.complete(null);

      expect(await applying, isFalse);
      expect(container.read(fansProvider)[2].preset, FanPreset.standard);
      expect(container.read(lightingProvider).brightness, 1);
    });
  });
}
