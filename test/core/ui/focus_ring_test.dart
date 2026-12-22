import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/focus_ring.dart';
import 'package:lumivent/core/ui/lumivent_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('outlines keyboard focus without moving the control', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: Center(
            child: FocusRing(
              radius: BorderRadius.circular(8),
              builder: (node) => InkWell(
                focusNode: node,
                onTap: () {},
                child: const SizedBox(width: 80, height: 40),
              ),
            ),
          ),
        ),
      ),
    );
    BoxDecoration ring() =>
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(FocusRing),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;

    final before = tester.getRect(find.byType(InkWell));
    expect(ring().border, isNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      ring().border,
      Border.all(color: LumiventColors.dark.accent, width: 2),
    );
    expect(tester.getRect(find.byType(InkWell)), before);

    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    expect(ring().border, isNull);
  });
}
