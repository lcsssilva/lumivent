import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/lumivent_colors.dart';
import 'package:lumivent/core/ui/status_tone.dart';

void main() {
  test('every tone has its own icon, so status never depends on color', () {
    final icons = StatusTone.values.map((t) => t.icon).toSet();
    expect(icons, hasLength(StatusTone.values.length));
  });

  test('colors come from the palette of each brightness', () {
    for (final colors in [LumiventColors.dark, LumiventColors.light]) {
      expect(StatusTone.ok.color(colors), colors.ok);
      expect(StatusTone.warn.color(colors), colors.warn);
      expect(StatusTone.danger.color(colors), colors.danger);
      expect(StatusTone.disconnected.color(colors), colors.warn);
      expect(StatusTone.neutral.color(colors), colors.muted);
    }
  });

  test('a lost device is shown as a warning, not as never found', () {
    const colors = LumiventColors.dark;
    expect(
      StatusTone.disconnected.color(colors),
      isNot(StatusTone.neutral.color(colors)),
    );
    expect(StatusTone.disconnected.icon, isNot(StatusTone.neutral.icon));
  });

  test('ok can be replaced by a caller color; other tones cannot', () {
    const colors = LumiventColors.dark;
    expect(StatusTone.ok.color(colors, ok: colors.accent), colors.accent);
    expect(StatusTone.warn.color(colors, ok: colors.accent), colors.warn);
  });
}
