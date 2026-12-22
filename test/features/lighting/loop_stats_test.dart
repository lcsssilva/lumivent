import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/lighting/lighting.dart';

void main() {
  test('LoopStats equality compares fps and send time', () {
    const a = LoopStats(fps: 30, sendMs: 1.5);
    const same = LoopStats(fps: 30, sendMs: 1.5);
    expect(a, same);
    expect(a.hashCode, same.hashCode);
    expect(a, isNot(const LoopStats(fps: 30, sendMs: null)));
    expect(a, isNot(const LoopStats(fps: 60, sendMs: 1.5)));
  });
}
