import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/fans/fans.dart';

FansConfig _tuned() => FansConfig.defaults()
    .replaced(
      FanGroupConfig(
        group: 1,
        name: 'Top',
        size: FanSize.mm140,
        preset: FanPreset.fixed,
        fixedPercent: 70,
        startStop: true,
        source: FanTempSource.gpuJunction,
        response: FanResponse.fast,
      ),
    )
    .replaced(
      FanGroupConfig(
        group: 2,
        name: '',
        preset: FanPreset.custom,
        customPoints: const [FanPoint(40, 30), FanPoint(80, 100)],
      ),
    );

void main() {
  group('FansConfig.withBehaviorOf', () {
    test('takes the curve of every group and keeps name and size', () {
      final current = FansConfig.defaults()
          .replaced(
            FanGroupConfig(group: 1, name: 'Bottom', size: FanSize.mm120),
          )
          .replaced(
            FanGroupConfig(group: 3, name: 'Rear', size: FanSize.mm140),
          );

      final merged = current.withBehaviorOf(_tuned());

      expect(merged[1].name, 'Bottom');
      expect(merged[1].size, FanSize.mm120);
      expect(merged[3].name, 'Rear');
      expect(merged[3].size, FanSize.mm140);
      expect(merged[1].preset, FanPreset.fixed);
      expect(merged[1].fixedPercent, 70);
      expect(merged[1].startStop, isTrue);
      expect(merged[1].source, FanTempSource.gpuJunction);
      expect(merged[1].response, FanResponse.fast);
      expect(merged[2].customPoints, const [
        FanPoint(40, 30),
        FanPoint(80, 100),
      ]);
      expect([for (final g in merged.groups) g.group], [0, 1, 2, 3]);
    });

    test('is idempotent', () {
      final once = FansConfig.defaults().withBehaviorOf(_tuned());
      final twice = once.withBehaviorOf(_tuned());
      expect(twice.hasBehaviorOf(once), isTrue);
      expect(twice[1].name, once[1].name);
    });
  });

  group('FansConfig.hasBehaviorOf', () {
    test('ignores name and size', () {
      final other = _tuned();
      final renamed = FansConfig.defaults()
          .withBehaviorOf(other)
          .replaced(
            FansConfig.defaults()
                .withBehaviorOf(other)[1]
                .copyWith(name: 'Other', size: FanSize.mm120),
          );
      expect(renamed.hasBehaviorOf(other), isTrue);
    });

    test('sees a changed curve, source, or response', () {
      final base = FansConfig.defaults().withBehaviorOf(_tuned());
      expect(base.hasBehaviorOf(_tuned()), isTrue);
      expect(
        base
            .replaced(base[2].withPoints(const [FanPoint(40, 31)]))
            .hasBehaviorOf(_tuned()),
        isFalse,
      );
      expect(
        base
            .replaced(base[1].copyWith(source: FanTempSource.cpuTctl))
            .hasBehaviorOf(_tuned()),
        isFalse,
      );
      expect(
        base
            .replaced(base[1].copyWith(response: FanResponse.smooth))
            .hasBehaviorOf(_tuned()),
        isFalse,
      );
    });

    test('compares saved user points', () {
      final a = FansConfig.defaults().replaced(
        FansConfig.defaults()[0].copyWith(
          userPoints: {
            FanPreset.user1: const [FanPoint(30, 20)],
          },
        ),
      );
      expect(a.hasBehaviorOf(FansConfig.defaults()), isFalse);
      expect(a.hasBehaviorOf(a), isTrue);
    });
  });
}
