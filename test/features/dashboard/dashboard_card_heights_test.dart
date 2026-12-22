// Cards of one row share a height and a top edge, at every column count, and
// the one-column layout and a 1.25 text scale lay out without an exception.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/dashboard/dashboard.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_card.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../goldens/golden_app.dart';
import '../../support/app_harness.dart';
import '../monitoring/smart_fixture.dart';
import 'dashboard_fixtures.dart';

void main() {
  // The default test font is far wider than Inter and overflows on its own.
  setUpAll(loadGoldenFonts);

  late FakeEngine engine;
  late ProviderContainer container;

  setUp(() {
    engine = FakeEngine();
    container = dashboardContainer(engine);
  });

  // Seven cards: CPU, GPU, memory, cooling, lighting, storage, alerts.
  const cardCount = 7;

  Future<void> pump(WidgetTester tester, {required Size size}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: withPortuguese(
          MaterialApp(
            theme: buildTheme(Brightness.dark),
            home: Scaffold(body: DashboardView(onOpen: (_) {})),
          ),
        ),
      ),
    );
    // Different content in each card, so the natural heights differ.
    engine.emit(devicesUpdate([DeviceStatus.ok, DeviceStatus.noPermission]));
    engine.emit(sensorsUpdate(healthyReading));
    engine.emit(
      const FansStatus([
        FanGroupStatus(group: 1, temp: 50, targetRpm: 1100, duty: 64),
        FanGroupStatus(group: 2, duty: 70, failsafe: true),
      ], hubOk: true),
    );
    engine.emit(lightingUpdate({LightDeviceId.chassis: LightOutputState.ok}));
    engine.emit(
      SsdsUpdated([
        SsdInfo(
          controller: 'nvme0',
          model: 'A',
          serial: '1',
          firmware: 'f',
          smart: smartLog(),
        ),
      ], DateTime(2026)),
    );
    await tester.pump();
    await tester.pump();
  }

  // The card rectangles in build order, which is also the Tab order.
  List<Rect> cardRects(WidgetTester tester) {
    final finder = find.byType(DashboardCard);
    expect(finder, findsNWidgets(cardCount));
    return [for (var i = 0; i < cardCount; i++) tester.getRect(finder.at(i))];
  }

  // Splits the cards into rows of [cols] in the order the view shows them.
  List<List<Rect>> rows(List<Rect> rects, int cols) => [
    for (var start = 0; start < rects.length; start += cols)
      rects.sublist(start, (start + cols).clamp(0, rects.length)),
  ];

  for (final (cols, width) in [(3, 1300.0), (2, 1000.0)]) {
    testWidgets('$cols columns: cards of a row share height and top', (
      tester,
    ) async {
      await pump(tester, size: Size(width, 1400));

      final rects = cardRects(tester);
      for (final row in rows(rects, cols)) {
        final first = row.first;
        for (final rect in row) {
          expect(rect.top, first.top, reason: 'same top edge in a row');
          expect(rect.height, first.height, reason: 'same height in a row');
        }
      }
      final firstRow = rows(rects, cols).first;
      expect(
        firstRow.map((r) => r.height).toSet(),
        hasLength(1),
        reason: 'the first row is stretched to its tallest card',
      );
    });
  }

  testWidgets('3 columns: the incomplete last row keeps the cell width', (
    tester,
  ) async {
    await pump(tester, size: const Size(1300, 1400));

    final rects = cardRects(tester);
    // Seven cards in 3 columns: the last row holds only the alerts card.
    expect(rects.last.width, closeTo(rects.first.width, 0.5));
    expect(rects.last.top, greaterThan(rects[3].top));
  });

  testWidgets('one column: no exception, cards stacked full width', (
    tester,
  ) async {
    await pump(tester, size: const Size(600, 1400));

    expect(tester.takeException(), isNull);
    final rects = cardRects(tester);
    for (var i = 1; i < rects.length; i++) {
      expect(rects[i].top, greaterThan(rects[i - 1].top));
      expect(rects[i].width, closeTo(rects.first.width, 0.5));
    }
  });

  testWidgets('text scale 1.25 with 3 columns: rows still share height', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.25;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await pump(tester, size: const Size(1300, 1400));
    // The scale reaches the cards: a 10-pixel length renders as 12.5.
    expect(
      MediaQuery.textScalerOf(tester.element(find.byType(DashboardView)))
          .scale(10),
      12.5,
    );
    expect(tester.takeException(), isNull);
    for (final row in rows(cardRects(tester), 3)) {
      for (final rect in row) {
        expect(rect.height, row.first.height);
      }
    }
  });

  testWidgets('text scale 1.25 with one column: no exception', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.25;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await pump(tester, size: const Size(600, 1400));
    expect(tester.takeException(), isNull);
    expect(cardRects(tester), hasLength(cardCount));
  });
}
