import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/setting_row.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a switch is announced with the title of its row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: SettingRow(
            title: 'Notifications',
            control: Switch(value: true, onChanged: (_) {}),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(Switch)),
      isSemantics(label: 'Notifications', isToggled: true),
    );
    semantics.dispose();
  });
}
