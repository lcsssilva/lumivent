import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/history/history.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/app_harness.dart';
import 'history_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;

  setUp(() {
    engine = FakeEngine();
    container = historyContainer(engine);
  });

  Future<void> pump(
    WidgetTester tester, {
    AppStrings? strings,
    Iterable<EngineEvent> events = const [],
  }) async {
    tester.view.physicalSize = const Size(1300, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The stale timer must be cancelled before the test ends.
    addTearDown(container.dispose);
    final view = MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: const Scaffold(body: HistoryView()),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: strings == null
            ? withPortuguese(view)
            : AppStringsScope(strings: strings, child: view),
      ),
    );
    events.forEach(engine.emit);
    await tester.pump();
  }

  final pt = AppStrings.pt;
  final en = AppStrings.en;

  testWidgets('waits for the trend and says it is kept only in memory', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text(pt.history.loading), findsOneWidget);
    expect(find.text(pt.history.memoryOnlyNote), findsOneWidget);
    expect(find.text(pt.history.emptyTitle), findsNothing);
    expect(engine.sent.whereType<RequestSensorTrend>(), hasLength(1));
  });

  testWidgets('an empty trend says there is no history yet', (tester) async {
    await pump(tester, events: [SensorTrendReplay(const SensorTrend())]);
    expect(find.text(pt.history.emptyTitle), findsOneWidget);
    expect(find.text(pt.history.loading), findsNothing);
  });

  testWidgets('data: components with min, average, and max per metric', (
    tester,
  ) async {
    await pump(tester, events: [SensorTrendReplay(longTrend())]);

    expect(find.text('CPU'), findsOneWidget);
    expect(find.text(pt.history.cpuTctl), findsOneWidget);
    expect(find.text(pt.history.usage), findsOneWidget);
    // Tctl 40..69 over the last 5 minutes, average 54.5 (rounded to 55 °C).
    expect(find.text('40 °C'), findsOneWidget);
    expect(find.text('69 °C'), findsOneWidget);
    expect(find.text('55 °C'), findsOneWidget);
    expect(find.text('20 %'), findsNWidgets(3));
    for (final label in [
      pt.history.current,
      pt.history.minimum,
      pt.history.average,
      pt.history.maximum,
    ]) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.text(pt.history.memoryOnlyNote), findsOneWidget);
    expect(find.text(pt.monitoring.staleReadings), findsNothing);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('choosing a longer period changes the figures', (tester) async {
    await pump(
      tester,
      events: [
        SensorTrendReplay(
          const SensorTrend()
              .added(sampleAt(0, {Metrics.cpuTctl: 30}))
              .added(sampleAt(1000, {Metrics.cpuTctl: 70})),
        ),
      ],
    );
    expect(find.text('30 °C'), findsNothing);
    expect(find.text('70 °C'), findsWidgets);

    await tester.tap(find.text(pt.history.range1Hour));
    await tester.pump();

    expect(find.text('30 °C'), findsWidgets);
    expect(find.text('70 °C'), findsWidgets);
    expect(find.text('50 °C'), findsOneWidget, reason: 'average of 30 and 70');
  });

  testWidgets('stale readings are noted', (tester) async {
    // The latest sample is old: sampling stopped.
    await pump(
      tester,
      events: [
        SensorTrendReplay(longTrend()),
        SensorsUpdated(
          SensorSample(DateTime(2020), const {Metrics.cpuTctl: 50}),
        ),
      ],
    );
    expect(find.text(pt.monitoring.staleReadings), findsOneWidget);
  });

  testWidgets('English smoke test', (tester) async {
    await pump(tester, strings: en, events: [SensorTrendReplay(longTrend())]);
    expect(find.text(en.history.cpuTctl), findsOneWidget);
    expect(find.text(en.history.range15Minutes), findsOneWidget);
    expect(find.text(en.history.memoryOnlyNote), findsOneWidget);
    expect(find.text('40 °C'), findsOneWidget);
  });
}
