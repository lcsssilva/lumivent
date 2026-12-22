import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/status_tone.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/app_harness.dart';
import '../dashboard/dashboard_fixtures.dart';
import '../hardware/hardware_fixtures.dart';
import 'memory_fans_repository.dart';

const _pump = 'board.fan.cpu';

void main() {
  late FakeEngine engine;
  late MemoryFansRepository repo;
  late ProviderContainer container;

  setUp(() {
    engine = FakeEngine();
    repo = MemoryFansRepository();
    container = dashboardContainer(engine, fans: repo);
  });

  final pt = AppStrings.pt;

  Future<void> pump(
    WidgetTester tester, {
    Iterable<EngineEvent> events = const [],
    Size size = const Size(1040, 1600),
    AppStrings? strings,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The stale timer must be cancelled before the test ends.
    addTearDown(container.dispose);
    final view = MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: const Scaffold(body: FansView()),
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
    await tester.pump();
  }

  SensorsUpdated reading([Map<String, double> extra = const {}]) =>
      sensorsUpdate({Metrics.cpuTctl: 60, Metrics.alv2Rpm(1): 1005, ...extra});

  FansStatus status({bool hubOk = true, bool failsafe = false}) => FansStatus([
    const FanGroupStatus(group: 0),
    FanGroupStatus(group: 1, duty: 75, failsafe: failsafe),
    const FanGroupStatus(group: 2),
    const FanGroupStatus(group: 3),
  ], hubOk: hubOk);

  bool presetsEnabled(WidgetTester tester) => tester
      .widgetList<ChoiceChip>(find.byType(ChoiceChip))
      .every((c) => c.onSelected != null);

  testWidgets('hub missing: banner, disabled controls, name still editable', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        reading(),
        scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.missing)]),
      ],
    );

    expect(
      find.textContaining('Hub AL V2: ${pt.devices.notFound}'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('hub-banner')), findsOneWidget);
    expect(find.byType(ChoiceChip), findsWidgets);
    expect(presetsEnabled(tester), isFalse);
    expect(
      tester
          .widget<Switch>(find.byKey(const ValueKey('opt-startstop')))
          .onChanged,
      isNull,
    );
    expect(
      tester
          .widget<SegmentedButton<Object?>>(
            find.byKey(const ValueKey('opt-response')),
          )
          .onSelectionChanged,
      isNull,
    );
    expect(
      tester
          .widget<SegmentedButton<Object?>>(
            find.byKey(const ValueKey('group-size')),
          )
          .onSelectionChanged,
      isNull,
    );
    expect(
      tester
          .widget<DropdownButton<FanTempSource>>(
            find.descendant(
              of: find.byKey(const ValueKey('opt-source')),
              matching: find.byType(DropdownButton<FanTempSource>),
            ),
          )
          .onChanged,
      isNull,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('opt-apply-all')))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('group-name')))
          .enabled,
      isNot(false),
    );

    // A tap on a preset sends nothing.
    await tester.tap(find.byKey(const ValueKey('preset-high')));
    await tester.pump();
    expect(engine.sent.whereType<SetFansConfig>(), isEmpty);
  });

  testWidgets('no permission: the banner carries the issue text', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        reading(),
        scanOf([
          deviceOf(
            DeviceKind.fans,
            status: DeviceStatus.noPermission,
            issue: DeviceIssue.udevRules,
          ),
        ]),
      ],
    );
    expect(find.textContaining(pt.devices.noPermission), findsOneWidget);
    expect(find.textContaining(pt.devices.udevRulesHint), findsOneWidget);
    expect(presetsEnabled(tester), isFalse);
  });

  testWidgets('a working hub has no banner and enabled controls', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        reading(),
        scanOf([deviceOf(DeviceKind.fans)]),
        status(),
      ],
    );
    expect(find.byKey(const ValueKey('hub-banner')), findsNothing);
    expect(presetsEnabled(tester), isTrue);
    await tester.tap(find.byKey(const ValueKey('preset-high')));
    await tester.pump();
    expect(engine.sent.whereType<SetFansConfig>(), isNotEmpty);
  });

  testWidgets('before the first scan the controls stay enabled', (
    tester,
  ) async {
    await pump(tester, events: [reading()]);
    expect(find.byKey(const ValueKey('hub-banner')), findsNothing);
    expect(presetsEnabled(tester), isTrue);
  });

  testWidgets('an outdated scan does not lock a hub the loop reports ok', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        reading(),
        scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.missing)]),
        status(),
      ],
    );
    expect(find.byKey(const ValueKey('hub-banner')), findsNothing);
    expect(presetsEnabled(tester), isTrue);
  });

  testWidgets('a disabled curve ignores drags', (tester) async {
    await pump(
      tester,
      events: [
        reading(),
        scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.missing)]),
      ],
    );
    final editor = find.byKey(const ValueKey('fan-curve-editor'));
    await tester.ensureVisible(editor);
    await tester.pump();
    final tl = tester.getTopLeft(editor);
    final size = tester.getSize(editor);
    final w = size.width - 64 - 44;
    final h = size.height - 28 - 12;
    final gesture = await tester.startGesture(
      tl + Offset(44 + .40 * w, 12 + h * (1 - .50)),
    );
    await gesture.moveBy(const Offset(0, -30));
    await gesture.moveBy(const Offset(0, -30));
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 500));
    expect(engine.sent.whereType<SetFansConfig>(), isEmpty);
    expect(repo.saves, 0);
  });

  testWidgets('a drag survives telemetry arriving in the middle', (
    tester,
  ) async {
    await pump(tester, events: [reading()]);
    final editor = find.byKey(const ValueKey('fan-curve-editor'));
    await tester.ensureVisible(editor);
    await tester.pump();
    final tl = tester.getTopLeft(editor);
    final size = tester.getSize(editor);
    final w = size.width - 64 - 44;
    final h = size.height - 28 - 12;
    final gesture = await tester.startGesture(
      tl + Offset(44 + .40 * w, 12 + h * (1 - .50)),
    );
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump();
    engine.emit(reading({Metrics.cpuTctl: 61}));
    engine.emit(status());
    await tester.pump();
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump();
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 500));

    final group = container.read(fansProvider)[1];
    expect(group.points[1].temp, 40);
    expect(group.points[1].percent, greaterThan(60));
    expect(repo.saves, 1);
  });

  testWidgets('a drag is saved when the hub is lost in the middle', (
    tester,
  ) async {
    await pump(tester, events: [reading()]);
    final editor = find.byKey(const ValueKey('fan-curve-editor'));
    await tester.ensureVisible(editor);
    await tester.pump();
    final tl = tester.getTopLeft(editor);
    final size = tester.getSize(editor);
    final w = size.width - 64 - 44;
    final h = size.height - 28 - 12;
    final gesture = await tester.startGesture(
      tl + Offset(44 + .40 * w, 12 + h * (1 - .50)),
    );
    await gesture.moveBy(const Offset(0, -30));
    await gesture.moveBy(const Offset(0, -30));
    await tester.pump();
    final dragged = container.read(fansProvider)[1].points[1];
    expect(dragged.percent, greaterThan(50));

    engine.emit(
      scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.missing)]),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('hub-banner')), findsOneWidget);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.saves, 1);
    expect(repo.config[1].points[1], dragged);
  });

  testWidgets('safe speed: a notice and a marked tile for that group', (
    tester,
  ) async {
    await pump(tester, events: [reading(), status(failsafe: true)]);
    expect(find.byKey(const ValueKey('failsafe-notice')), findsOneWidget);
    expect(find.text(pt.fans.failsafeNotice), findsOneWidget);
    expect(find.byKey(const ValueKey('group-failsafe-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('group-failsafe-2')), findsNothing);
  });

  testWidgets('no safe-speed notice while the curve is followed', (
    tester,
  ) async {
    await pump(tester, events: [reading(), status()]);
    expect(find.byKey(const ValueKey('failsafe-notice')), findsNothing);
    expect(find.byKey(const ValueKey('group-failsafe-1')), findsNothing);
  });

  testWidgets('stale readings show the note and dim only live values', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        sensorsUpdate({
          Metrics.cpuTctl: 60,
          Metrics.alv2Rpm(1): 1005,
          _pump: 2400,
        }, at: DateTime.now().subtract(const Duration(seconds: 30))),
      ],
    );
    expect(find.text(pt.monitoring.staleReadings), findsOneWidget);
    double opacityOf(Finder of) => tester
        .widget<Opacity>(
          find.ancestor(of: of, matching: find.byType(Opacity)).first,
        )
        .opacity;
    expect(opacityOf(find.byKey(const ValueKey('read-only-$_pump'))), .5);
    expect(opacityOf(find.text('1.005 RPM').first), .5);
    // Saved configuration is not dimmed.
    final presets = find.byKey(const ValueKey('preset-standard'));
    expect(
      find.ancestor(
        of: presets,
        matching: find.byWidgetPredicate((w) => w is Opacity && w.opacity < 1),
      ),
      findsNothing,
    );
  });

  testWidgets('fresh readings have no stale note', (tester) async {
    await pump(tester, events: [reading()]);
    expect(find.text(pt.monitoring.staleReadings), findsNothing);
  });

  testWidgets('an invalid RPM is named, not shown as a number', (tester) async {
    await pump(
      tester,
      events: [
        sensorsUpdate(
          {Metrics.cpuTctl: 60, Metrics.alv2Rpm(2): 900},
          invalid: [Metrics.alv2Rpm(1)],
        ),
      ],
    );
    // Group 1 reported an implausible value: the tile says so.
    expect(find.text(pt.monitoring.invalidReading), findsWidgets);
    expect(find.text('0 RPM'), findsNothing);
  });

  testWidgets('read-only section: empty message when nothing was seen', (
    tester,
  ) async {
    await pump(tester, events: [reading()]);
    expect(find.text(pt.fans.readOnlyTitle), findsOneWidget);
    expect(find.text(pt.fans.readOnlyHint), findsOneWidget);
    expect(find.text(pt.fans.readOnlyEmpty), findsOneWidget);
  });

  testWidgets('read-only section lists pump, header, and GPU fan', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        reading({
          _pump: 2400,
          'board.fan.sys1': 0,
          Metrics.gpuFan: 0,
          Metrics.gpuJunction: 40,
        }),
      ],
    );
    expect(find.text(pt.fans.readOnlyEmpty), findsNothing);
    expect(find.text('Bomba (CPU_FAN)'), findsOneWidget);
    expect(find.text('2.400 rpm'), findsOneWidget);
    expect(find.text(pt.fans.gpuFanLabel), findsOneWidget);
    expect(
      find.byKey(const ValueKey('read-only-${Metrics.gpuFan}')),
      findsOneWidget,
    );
    expect(find.text(pt.monitoring.fanStoppedZeroFan), findsOneWidget);
  });

  testWidgets('the selected source without a reading is flagged', (
    tester,
  ) async {
    final config = repo.config;
    repo.config = config.replaced(
      config[1].copyWith(source: FanTempSource.boardVrm),
    );
    container.dispose();
    container = dashboardContainer(engine, fans: repo);
    await pump(tester, events: [reading()]);
    expect(find.byKey(const ValueKey('source-value-boardVrm')), findsOneWidget);
    expect(find.text(pt.fans.noReading), findsWidgets);
  });

  testWidgets('renaming the selected group saves the new name', (tester) async {
    await pump(tester, events: [reading(), status()]);
    final field = find.byKey(const ValueKey('group-name'));
    await tester.enterText(field, '  Exhaust  ');
    // Moving focus away commits the name once.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    expect(container.read(fansProvider)[1].name, 'Exhaust');
    expect(repo.saves, 1);
    expect(engine.sent.whereType<SetFansConfig>(), isNotEmpty);
  });

  testWidgets('an empty name is rejected and the old name restored', (
    tester,
  ) async {
    await pump(tester, events: [reading(), status()]);
    final field = find.byKey(const ValueKey('group-name'));
    await tester.enterText(field, 'Exhaust');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(container.read(fansProvider)[1].name, 'Exhaust');

    await tester.enterText(field, '   ');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    expect(container.read(fansProvider)[1].name, 'Exhaust');
    expect(repo.saves, 1);
    expect(tester.widget<TextField>(field).controller!.text, 'Exhaust');
  });

  testWidgets('a failed loop cycle marks the hub in the header', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        reading(),
        scanOf([deviceOf(DeviceKind.fans)]),
        status(hubOk: false),
      ],
    );

    expect(find.text(pt.fans.hubUnavailable), findsWidgets);
  });

  testWidgets('English smoke test', (tester) async {
    await pump(
      tester,
      strings: AppStrings.en,
      events: [
        reading({_pump: 2400}),
        scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.missing)]),
      ],
    );
    expect(find.text('Other fans and pump (read-only)'), findsOneWidget);
    expect(find.textContaining('AL V2 hub: Not found'), findsOneWidget);
    expect(find.text('Pump (CPU_FAN)'), findsOneWidget);
  });

  testWidgets('a hub lost during the session reads as disconnected', (
    tester,
  ) async {
    await pump(
      tester,
      strings: AppStrings.en,
      events: [
        scanOf([deviceOf(DeviceKind.fans)]),
      ],
    );
    engine.emit(
      scanOf([deviceOf(DeviceKind.fans, status: DeviceStatus.missing)]),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('AL V2 hub: Disconnected'), findsOneWidget);
    expect(find.textContaining('Not found'), findsNothing);
    expect(find.byIcon(StatusTone.disconnected.icon), findsOneWidget);
  });

  testWidgets('everything at once fits 1040x680 without overflow', (
    tester,
  ) async {
    await pump(
      tester,
      size: const Size(1040, 680),
      events: [
        sensorsUpdate({
          Metrics.cpuTctl: 60,
          Metrics.alv2Rpm(1): 1005,
          _pump: 2400,
          'board.fan.sys1': 700,
          Metrics.gpuFan: 900,
        }, at: DateTime.now().subtract(const Duration(seconds: 30))),
        scanOf([
          deviceOf(
            DeviceKind.fans,
            status: DeviceStatus.noPermission,
            issue: DeviceIssue.udevRules,
          ),
        ]),
        status(hubOk: false, failsafe: true),
      ],
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('hub-banner')), findsOneWidget);
    expect(find.byKey(const ValueKey('failsafe-notice')), findsOneWidget);
  });
}
