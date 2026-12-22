// The environment checks run off the frame: while they do, the page and the
// report say so, and a refresh keeps the previous result.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/system/presentation/diagnostics_report.dart';
import 'package:lumivent/features/system/presentation/view_models/diagnostics_view_model.dart';
import 'package:lumivent/features/system/system.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../dashboard/dashboard_fixtures.dart';
import 'diagnostics_fixtures.dart';
import 'pending_diagnostics.dart';

void main() {
  late FakeEngine engine;
  late PendingDiagnostics diagnostics;
  late ProviderContainer container;

  setUp(() {
    engine = FakeEngine();
    diagnostics = PendingDiagnostics();
    container = dashboardContainer(
      engine,
      overrides: [
        environmentDiagnosticsProvider.overrideWithValue(diagnostics),
      ],
    );
  });
  tearDown(() => container.dispose());

  String report() => diagnosticsReport(
    container.read(diagnosticsViewModelProvider),
    AppStrings.en,
  );

  test('the first run is reported as checking', () async {
    container.listen(diagnosticsViewModelProvider, (_, _) {});

    final ui = container.read(diagnosticsViewModelProvider);
    expect(ui.environmentChecks, isEmpty);
    expect(ui.checkingEnvironment, isTrue);
    expect(report(), contains(AppStrings.en.system.checking));
  });

  test('a new scan keeps the previous result while it runs', () async {
    container.listen(diagnosticsViewModelProvider, (_, _) {});
    diagnostics.runs.single.complete(environmentChecks);
    await pumpEventQueue();

    engine.emit(DevicesChanged(diagnosticsSnapshot));
    await pumpEventQueue();

    expect(diagnostics.runs, hasLength(2));
    final ui = container.read(diagnosticsViewModelProvider);
    expect(ui.checkingEnvironment, isTrue);
    expect(ui.environmentChecks, environmentChecks);
    expect(report(), contains('udev rules'));
  });

  test('a run that fails says so instead of listing nothing', () async {
    container.listen(diagnosticsViewModelProvider, (_, _) {});
    diagnostics.runs.single.completeError(StateError('sysfs'));
    await pumpEventQueue();

    final ui = container.read(diagnosticsViewModelProvider);
    expect(ui.checkingEnvironment, isFalse);
    expect(report(), contains(AppStrings.en.system.checksFailed));
  });

  testWidgets('the card says it is checking', (tester) async {
    tester.view.physicalSize = const Size(1300, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: DiagnosticsView())),
      ),
    );

    expect(find.text(AppStrings.en.system.checking), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
