import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/empty_state.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) => MaterialApp(
  theme: buildTheme(Brightness.dark),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('the compact layout lines the icon up with the text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const EmptyState(
          icon: Icons.timeline_outlined,
          title: 'Nothing yet',
          body: 'Readings appear here.',
        ),
      ),
    );
    expect(find.text('Nothing yet'), findsOneWidget);
    expect(find.text('Readings appear here.'), findsOneWidget);
    expect(find.byIcon(Icons.timeline_outlined), findsOneWidget);
    final icon = tester.getTopLeft(find.byIcon(Icons.timeline_outlined));
    final title = tester.getTopLeft(find.text('Nothing yet'));
    expect(icon.dx, lessThan(title.dx));
  });

  testWidgets('the centered layout stacks the icon above the text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const EmptyState(
          centered: true,
          icon: Icons.auto_awesome_outlined,
          title: 'No effects',
          body: 'Import one to start.',
        ),
      ),
    );
    final icon = tester.getCenter(find.byIcon(Icons.auto_awesome_outlined));
    final title = tester.getCenter(find.text('No effects'));
    final body = tester.getCenter(find.text('Import one to start.'));
    expect(icon.dy, lessThan(title.dy));
    expect(title.dy, lessThan(body.dy));
    expect(icon.dx, title.dx);
    expect(title.dx, body.dx);
  });

  testWidgets('the centered layout scrolls instead of overflowing when short', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 600,
            height: 40,
            child: EmptyState(
              centered: true,
              icon: Icons.auto_awesome_outlined,
              title: 'No effects',
              body: 'Import an effect to see it here.',
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
