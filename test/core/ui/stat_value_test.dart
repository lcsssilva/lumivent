import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/stat_value.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) => MaterialApp(
  theme: buildTheme(Brightness.dark),
  home: Scaffold(
    body: Center(child: SizedBox(width: 200, child: child)),
  ),
);

void main() {
  testWidgets('the value uses tabular figures and is emphasized', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(const StatValue(label: 'Temp', value: '61 °C')),
    );
    final style = tester.widget<Text>(find.text('61 °C')).style;
    expect(style?.fontFeatures, contains(const FontFeature.tabularFigures()));
    expect(style?.fontWeight, FontWeight.w600);
    expect(find.text('Temp'), findsOneWidget);
  });

  testWidgets('the detail line and the footer are optional', (tester) async {
    await tester.pumpWidget(
      _host(const StatValue(label: 'Temp', value: '61 °C')),
    );
    expect(find.byKey(const Key('footer')), findsNothing);
    final plain = tester.getSize(find.byType(StatValue)).height;

    await tester.pumpWidget(
      _host(
        const StatValue(
          label: 'Temp',
          value: '61 °C',
          detail: 'max 80 °C',
          footer: SizedBox(key: Key('footer'), height: 10),
        ),
      ),
    );
    expect(find.text('max 80 °C'), findsOneWidget);
    expect(find.byKey(const Key('footer')), findsOneWidget);
    expect(tester.getSize(find.byType(StatValue)).height, greaterThan(plain));
  });

  testWidgets('the color applies to the value only', (tester) async {
    await tester.pumpWidget(
      _host(const StatValue(label: 'Temp', value: '61 °C', color: Colors.red)),
    );
    expect(tester.widget<Text>(find.text('61 °C')).style?.color, Colors.red);
    expect(
      tester.widget<Text>(find.text('Temp')).style?.color,
      isNot(Colors.red),
    );
  });

  testWidgets('the alignment moves the lines to the end', (tester) async {
    await tester.pumpWidget(
      _host(
        const StatValue(
          label: 'Avg',
          value: '61 °C',
          alignment: CrossAxisAlignment.end,
        ),
      ),
    );
    final column = tester.widget<Column>(
      find.descendant(
        of: find.byType(StatValue),
        matching: find.byType(Column),
      ),
    );
    expect(column.crossAxisAlignment, CrossAxisAlignment.end);
  });
}
