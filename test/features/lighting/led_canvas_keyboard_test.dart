import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/lighting/domain/canvas/canvas_rect.dart';
import 'package:lumivent/features/lighting/domain/config/lighting_config.dart';
import 'package:lumivent/features/lighting/domain/light_device.dart';
import 'package:lumivent/features/lighting/presentation/widgets/led_canvas.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';

void main() {
  late LightingConfig config;
  late int placements;
  late FocusNode before, after;

  setUp(() {
    config = LightingConfig();
    placements = 0;
    before = FocusNode();
    after = FocusNode();
  });

  CanvasRect board() => config.device(LightDeviceId.motherboard).placement;

  Future<void> pump(WidgetTester tester, {LightDeviceId? selected}) async {
    await tester.pumpWidget(
      withPortuguese(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  TextButton(
                    focusNode: before,
                    onPressed: () {},
                    child: const Text('before'),
                  ),
                  SizedBox(
                    width: 480,
                    child: LedCanvas(
                      config: config,
                      time: ValueNotifier<double>(0),
                      selected: selected,
                      onSelect: (_) {},
                      onPlace: (id, r) => setState(() {
                        placements++;
                        config = config.withDevice(
                          id,
                          config.device(id).copyWith(placement: r),
                        );
                      }),
                    ),
                  ),
                  TextButton(
                    focusNode: after,
                    onPressed: () {},
                    child: const Text('after'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    before.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    List<LogicalKeyboardKey> holding = const [],
  }) async {
    for (final k in holding) {
      await tester.sendKeyDownEvent(k);
    }
    await tester.sendKeyEvent(key);
    for (final k in holding) {
      await tester.sendKeyUpEvent(k);
    }
    await tester.pump();
  }

  const shift = LogicalKeyboardKey.shiftLeft;
  const control = LogicalKeyboardKey.controlLeft;

  testWidgets('arrows move the selected device, Shift in larger steps', (
    tester,
  ) async {
    await pump(tester, selected: LightDeviceId.motherboard);
    // Default motherboard: (10, 45) 100x100.
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(board(), const CanvasRect(11, 46, 100, 100));
    await press(tester, LogicalKeyboardKey.arrowLeft, holding: [shift]);
    await press(tester, LogicalKeyboardKey.arrowLeft, holding: [shift]);
    expect(board(), const CanvasRect(0, 46, 100, 100));
    expect(placements, 4);
    // Already at the edge: nothing to save.
    await press(tester, LogicalKeyboardKey.arrowLeft);
    expect(placements, 4);
  });

  testWidgets('Ctrl+arrows resize with the mouse limits', (tester) async {
    await pump(tester, selected: LightDeviceId.motherboard);
    await press(tester, LogicalKeyboardKey.arrowRight, holding: [control]);
    await press(tester, LogicalKeyboardKey.arrowUp, holding: [control]);
    expect(board(), const CanvasRect(10, 45, 101, 99));
    for (var i = 0; i < 40; i++) {
      await press(
        tester,
        LogicalKeyboardKey.arrowUp,
        holding: [control, shift],
      );
    }
    expect(board().h, 6);
    for (var i = 0; i < 40; i++) {
      await press(
        tester,
        LogicalKeyboardKey.arrowRight,
        holding: [control, shift],
      );
    }
    expect(board().w, 310);
  });

  testWidgets('without a selection the arrows are not captured', (
    tester,
  ) async {
    await pump(tester);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(placements, 0);
    expect(after.hasFocus, isTrue, reason: 'default directional focus');
  });

  testWidgets('Tab leaves the canvas', (tester) async {
    await pump(tester, selected: LightDeviceId.motherboard);
    await press(tester, LogicalKeyboardKey.tab);
    expect(after.hasFocus, isTrue);
  });
}
