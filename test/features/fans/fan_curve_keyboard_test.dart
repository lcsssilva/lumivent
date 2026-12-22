import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/fans/domain/fan_curve.dart';
import 'package:lumivent/features/fans/domain/fan_group_config.dart';
import 'package:lumivent/features/fans/domain/fan_point.dart';
import 'package:lumivent/features/fans/domain/fan_presets.dart';
import 'package:lumivent/features/fans/presentation/widgets/fan_curve_editor.dart';
import 'package:lumivent/features/fans/presentation/widgets/fan_curve_live.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';

void main() {
  late FanGroupConfig group;
  late int commits;
  late int backShortcuts;
  late FocusNode before, after;

  setUp(() {
    group = const FanGroupConfig(group: 0, name: '');
    commits = 0;
    backShortcuts = 0;
    before = FocusNode();
    after = FocusNode();
  });

  Future<void> pump(WidgetTester tester, {bool enabled = true}) async {
    await tester.pumpWidget(
      withPortuguese(
        MaterialApp(
          theme: buildTheme(Brightness.dark),
          home: Scaffold(
            body: CallbackShortcuts(
              bindings: {
                const SingleActivator(
                  LogicalKeyboardKey.arrowLeft,
                  alt: true,
                ): () =>
                    backShortcuts++,
              },
              child: StatefulBuilder(
                builder: (context, setState) => Column(
                  children: [
                    TextButton(
                      focusNode: before,
                      onPressed: () {},
                      child: const Text('before'),
                    ),
                    FanCurveEditor(
                      group: group,
                      enabled: enabled,
                      live: const FanCurveLive(),
                      onChanged: (g) => setState(() => group = g),
                      onCommit: () => commits++,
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
      ),
    );
    before.requestFocus();
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
  }

  Future<void> shifted(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await press(tester, key);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
  }

  Finder semantics(String label) => find.bySemanticsLabel(RegExp(label));

  testWidgets('arrows move the selected point and save once per press', (
    tester,
  ) async {
    await pump(tester);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.tab);
    expect(semantics('Ponto 2 de 5: 40 °C, 50 %'), findsOneWidget);

    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(group.points[1], const FanPoint(41, 51));
    expect(commits, 2);

    await shifted(tester, LogicalKeyboardKey.arrowDown);
    await shifted(tester, LogicalKeyboardKey.arrowLeft);
    expect(group.points[1], const FanPoint(36, 46));
    expect(semantics('Ponto 2 de 5: 36 °C, 46 %'), findsOneWidget);
  });

  testWidgets('a held arrow saves only when it is released', (tester) async {
    await pump(tester);
    await press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(group.points[0].percent, 22);
    expect(commits, 0);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(commits, 1);
  });

  testWidgets('Tab walks the points and always leaves the chart', (
    tester,
  ) async {
    await pump(tester);
    for (var i = 0; i < 5; i++) {
      await press(tester, LogicalKeyboardKey.tab);
      expect(after.hasFocus, isFalse);
    }
    await press(tester, LogicalKeyboardKey.tab);
    expect(after.hasFocus, isTrue);

    // Backwards it enters at the last point and leaves before the first.
    await shifted(tester, LogicalKeyboardKey.tab);
    expect(semantics('Ponto 5 de 5'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await shifted(tester, LogicalKeyboardKey.tab);
    }
    expect(before.hasFocus, isTrue);
  });

  testWidgets('Insert adds and Delete removes within the limits', (
    tester,
  ) async {
    await pump(tester);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.insert);
    expect(group.points, hasLength(6));
    expect(commits, 1);
    expect(semantics('Ponto 2 de 6'), findsOneWidget);

    for (var i = 0; i < 9; i++) {
      await press(tester, LogicalKeyboardKey.insert);
    }
    expect(group.points, hasLength(FanPresets.maxPoints));

    for (var i = 0; i < 9; i++) {
      await press(tester, LogicalKeyboardKey.delete);
    }
    expect(group.points, hasLength(1));
  });

  testWidgets('modified arrows are left to the app shortcuts', (tester) async {
    await pump(tester);
    await press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    expect(backShortcuts, 1);
    expect(group.preset, FanPreset.standard);
  });

  testWidgets('a disabled chart is not focusable', (tester) async {
    await pump(tester, enabled: false);
    await press(tester, LogicalKeyboardKey.tab);
    expect(after.hasFocus, isTrue);
  });
}
