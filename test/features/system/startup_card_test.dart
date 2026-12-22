import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/system/system.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(
  WidgetTester tester, {
  required AsyncValue<AutostartState> autostart,
  required Future<void> Function(bool) onChanged,
  AppStrings strings = AppStrings.pt,
}) async {
  await tester.pumpWidget(
    AppStringsScope(
      strings: strings,
      child: MaterialApp(
        theme: buildTheme(Brightness.dark),
        home: Scaffold(
          body: StartupCard(
            autostart: autostart,
            location: '/home/u/.config/systemd/user/lumivent.service',
            onChanged: onChanged,
          ),
        ),
      ),
    ),
  );
}

void main() {
  final pt = AppStrings.pt;

  testWidgets('shows the unit location and an enabled switch', (tester) async {
    final calls = <bool>[];
    await _pump(
      tester,
      autostart: const AsyncValue.data(
        AutostartState(enabled: true, stale: false),
      ),
      onChanged: (on) async => calls.add(on),
    );

    expect(find.text(pt.settings.startup), findsOneWidget);
    expect(find.text(pt.settings.startAtLogin), findsOneWidget);
    expect(
      find.text(
        pt.settings.systemdUnit(
          '/home/u/.config/systemd/user/lumivent.service',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(pt.settings.staleUnit), findsNothing);
    final toggle = tester.widget<Switch>(find.byType(Switch));
    expect(toggle.value, isTrue);
    expect(toggle.onChanged, isNotNull);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(calls, [false]);
  });

  testWidgets('a stale unit is flagged while the switch stays usable', (
    tester,
  ) async {
    await _pump(
      tester,
      autostart: const AsyncValue.data(
        AutostartState(enabled: false, stale: true),
      ),
      onChanged: (_) async {},
    );

    expect(find.text(pt.settings.staleUnit), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('a failed operation shows the translated technical detail', (
    tester,
  ) async {
    await _pump(
      tester,
      autostart: AsyncValue.error(
        AutostartException(
          AutostartError.systemctlFailed,
          command: 'systemctl --user enable lumivent.service',
          stderr: 'Failed to connect to bus',
        ),
        StackTrace.current,
      ),
      onChanged: (_) async {},
    );

    expect(
      find.text(
        pt.system.autostartFailed(
          'systemctl --user enable lumivent.service',
          'Failed to connect to bus',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('an unexpected error falls back to its technical text', (
    tester,
  ) async {
    await _pump(
      tester,
      autostart: AsyncValue.error(StateError('unexpected'), StackTrace.current),
      onChanged: (_) async {},
    );

    expect(find.textContaining(pt.common.technicalDetails), findsOneWidget);
    expect(find.textContaining('unexpected'), findsOneWidget);
  });

  testWidgets('the switch is disabled while loading', (tester) async {
    await _pump(
      tester,
      autostart: const AsyncValue.loading(),
      onChanged: (_) async {},
    );

    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
  });

  testWidgets('English smoke test', (tester) async {
    await _pump(
      tester,
      strings: AppStrings.en,
      autostart: const AsyncValue.data(
        AutostartState(enabled: true, stale: false),
      ),
      onChanged: (_) async {},
    );

    expect(find.text('Startup'), findsOneWidget);
    expect(find.text('Start at login'), findsOneWidget);
  });
}
