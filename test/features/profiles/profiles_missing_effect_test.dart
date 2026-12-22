// Removing an installed effect leaves profiles pointing at it: applying one
// must not persist an effect that is not there.
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/profiles.dart';

import '../explore/explore_fixtures.dart';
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
}
