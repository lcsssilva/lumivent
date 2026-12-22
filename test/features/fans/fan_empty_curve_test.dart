// A curve without points cannot be drawn or edited, so it never exists.
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/fans/domain/fan_curve.dart';
import 'package:lumivent/features/fans/domain/fan_group_config.dart';
import 'package:lumivent/features/fans/domain/fan_presets.dart';
import 'package:lumivent/features/fans/infrastructure/fans_codec.dart';

void main() {
  test('empty saved point lists fall back to the factory points', () {
    final group = decodeFans({
      'groups': [
        {
          'preset': 'custom',
          'customPoints': <Object?>[],
          'userPoints': {'user1': <Object?>[]},
        },
      ],
    })[0];

    expect(group.customPoints, FanPresets.standard);
    expect(group.userPoints, isEmpty);
    expect(group.points, FanPresets.standard);
  });

  test('the active curve always has a point', () {
    const custom = FanGroupConfig(
      group: 0,
      name: '',
      preset: FanPreset.custom,
      customPoints: [],
    );
    const user = FanGroupConfig(
      group: 0,
      name: '',
      preset: FanPreset.user1,
      userPoints: {FanPreset.user1: []},
    );

    expect(custom.points, FanPresets.standard);
    expect(user.points, FanPresets.quiet);
    // What the engine interpolates is the same curve.
    expect(
      custom.targetRpm(55),
      custom.copyWith(preset: FanPreset.standard).targetRpm(55),
    );
  });
}
