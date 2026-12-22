import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/error_snack_bar.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('an error snackbar is readable (${brightness.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(brightness),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    ScaffoldMessenger.of(context)
                        .showSnackBar(errorSnackBar(context, 'broken')),
                child: const Text('show'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('show'));
      await tester.pumpAndSettle();

      final background = tester
          .widget<SnackBar>(find.byType(SnackBar))
          .backgroundColor!;
      final text = tester
          .widget<RichText>(
            find.descendant(
              of: find.text('broken'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;
      expect(_contrast(text, background), greaterThanOrEqualTo(4.5));
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });
  }
}
