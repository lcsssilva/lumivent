import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/monitoring/application/sensors_stale_notifier.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/application/preferences_notifier.dart';
import 'package:material_ui/material_ui.dart';

import '../../fake_engine.dart';
import '../../support/app_harness.dart';
import '../../support/memory_alerts_repository.dart';
import '../../support/memory_preferences_repository.dart';
import '../../support/recording_desktop_notifier.dart';
import '../fans/memory_fans_repository.dart';
import '../monitoring/smart_fixture.dart';
import 'fake_alert_clock.dart';

void main() {
  late FakeEngine engine;
  late FakeAlertClock clock;
  late MemoryAlertsRepository repo;
  late ProviderContainer container;
  final opened = <AlertArea>[];

  void start({AlertsConfig config = const AlertsConfig()}) {
    opened.clear();
    engine = FakeEngine();
    clock = FakeAlertClock();
    repo = MemoryAlertsRepository(config);
    container = ProviderContainer(
      overrides: [
        engineProvider.overrideWithValue(engine),
        alertsRepositoryProvider.overrideWithValue(repo),
        desktopNotifierProvider.overrideWithValue(RecordingDesktopNotifier()),
        alertsClockProvider.overrideWithValue(clock.now),
        sensorClockProvider.overrideWithValue(clock.now),
        preferencesRepositoryProvider.overrideWithValue(
          MemoryPreferencesRepository(),
        ),
        fansRepositoryProvider.overrideWithValue(MemoryFansRepository()),
      ],
    );
    addTearDown(container.dispose);
  }

  Future<void> pump(WidgetTester tester, {AppStrings? strings}) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final view = MaterialApp(
      theme: buildTheme(Brightness.dark),
      home: Scaffold(body: AlertsView(onOpen: opened.add)),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: strings == null
            ? withPortuguese(view)
            : AppStringsScope(strings: strings, child: view),
      ),
    );
    await tester.pump();
  }

  Future<void> emitSsd(WidgetTester tester, {int percentageUsed = 2}) async {
    clock.advance(const Duration(seconds: 1));
    engine.emit(
      SsdsUpdated([
        SsdInfo(
          controller: 'nvme0',
          model: 'Drive',
          serial: '1',
          firmware: '1',
          smart: smartLog(percentageUsed: percentageUsed),
        ),
      ], clock.t),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('English smoke test: empty alerts screen', (tester) async {
    start();
    await pump(tester, strings: AppStrings.en);

    expect(find.text('Active alerts'), findsOneWidget);
    expect(find.text('No active alerts.'), findsOneWidget);
    expect(find.text('This session'), findsOneWidget);
    expect(
      find.text('No alerts have cleared since the app started.'),
      findsOneWidget,
    );
    expect(find.text('Alert settings'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Desktop notifications'), findsOneWidget);
    expect(find.text('CPU temperature limit'), findsOneWidget);
    expect(find.text('Alertas ativos'), findsNothing);
  });

  testWidgets('an active alert shows severity, detail, time, and opens', (
    tester,
  ) async {
    start();
    await pump(tester);
    await emitSsd(tester, percentageUsed: 95);

    final pt = AppStrings.pt;
    expect(find.text(pt.alerts.ssdHealthCautionTitle), findsOneWidget);
    expect(find.text(pt.alerts.severityWarning), findsOneWidget);
    expect(
      find.text(pt.alerts.ssdHealthCautionDetail('Drive')),
      findsOneWidget,
    );
    expect(find.text(pt.alerts.noActive), findsNothing);
    expect(find.textContaining('Desde '), findsOneWidget);

    await tester.tap(find.text(pt.alerts.open));
    await tester.pump();
    expect(opened, [AlertArea.storage]);
  });

  testWidgets('a cleared alert moves from active to this session', (
    tester,
  ) async {
    start();
    await pump(tester);
    await emitSsd(tester, percentageUsed: 95);
    expect(
      find.text(AppStrings.pt.alerts.ssdHealthCautionTitle),
      findsOneWidget,
    );

    await emitSsd(tester, percentageUsed: 2);
    expect(find.text(AppStrings.pt.alerts.noActive), findsOneWidget);
    expect(
      find.text(AppStrings.pt.alerts.ssdHealthCautionTitle),
      findsOneWidget,
      reason: 'kept in history',
    );
    expect(find.textContaining('até'), findsOneWidget);
    expect(find.text(AppStrings.pt.alerts.open), findsNothing);
  });

  testWidgets('master switch off shows the notice', (tester) async {
    start(config: const AlertsConfig(enabled: false));
    await pump(tester);
    expect(find.text(AppStrings.pt.alerts.offTitle), findsOneWidget);
    expect(find.text(AppStrings.pt.alerts.offNotice), findsOneWidget);
  });

  testWidgets('settings switches and threshold stepper change the settings', (
    tester,
  ) async {
    start();
    await pump(tester);
    final s = AppStrings.pt.alerts;
    final enabled = find.byKey(const ValueKey('alerts-enabled'));
    await tester.ensureVisible(enabled);
    await tester.tap(enabled);
    await tester.pump();
    expect(repo.config.enabled, isFalse);
    expect(repo.saves, 1);
    expect(find.text(s.offTitle), findsOneWidget);

    await tester.ensureVisible(enabled);
    await tester.tap(enabled);
    await tester.pump();
    expect(repo.config.enabled, isTrue);

    final notifications = find.byKey(const ValueKey('alerts-notifications'));
    await tester.ensureVisible(notifications);
    await tester.tap(notifications);
    await tester.pump();
    expect(repo.config.notifications, isFalse);

    final cpuRow = find.byKey(
      ValueKey('limit-${AlertKind.cpuTemperature.name}'),
    );
    await tester.ensureVisible(cpuRow);
    await tester.pump();
    expect(find.text('95 °C'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: cpuRow,
        matching: find.byTooltip(s.raiseLimit(s.cpuLimit)),
      ),
    );
    await tester.pump();
    expect(repo.config.cpu.celsius, 96);
    expect(find.text('96 °C'), findsOneWidget);

    await tester.tap(
      find.descendant(of: cpuRow, matching: find.byType(Switch)),
    );
    await tester.pump();
    expect(repo.config.cpu.enabled, isFalse);
    final disabledButton = tester.widget<IconButton>(
      find.descendant(of: cpuRow, matching: find.byType(IconButton)).last,
    );
    expect(disabledButton.onPressed, isNull);

    final fanSwitch = find.byKey(const ValueKey('alerts-fans'));
    await tester.ensureVisible(fanSwitch);
    await tester.tap(fanSwitch);
    await tester.pump();
    expect(repo.config.fanAlerts, isFalse);
  });
}
