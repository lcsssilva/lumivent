import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/i18n/app_strings_scope.dart';
import 'package:lumivent/core/ui/theme.dart';
import 'package:lumivent/features/alerts/domain/alert_kind.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_alerts_ui_state.dart';
import 'package:lumivent/features/dashboard/presentation/widgets/dashboard_alerts_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/sample_alert.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    DashboardAlertsUiState state, {
    AppStrings? strings,
    VoidCallback? onOpen,
  }) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.dark),
        home: Scaffold(
          body: AppStringsScope(
            strings: strings ?? AppStrings.en,
            child: DashboardAlertsCard(alerts: state, onOpen: onOpen ?? () {}),
          ),
        ),
      ),
    );
  }

  testWidgets('off and no active alerts show their notes', (tester) async {
    final s = AppStrings.en.alerts;
    await pump(tester, const DashboardAlertsUiState(enabled: false));
    expect(find.text(s.dashboardTitle), findsOneWidget);
    expect(find.text(s.dashboardOff), findsOneWidget);
    expect(find.text(s.dashboardNone), findsNothing);

    await pump(tester, const DashboardAlertsUiState(enabled: true));
    expect(find.text(s.dashboardNone), findsOneWidget);
    expect(find.text(s.dashboardOff), findsNothing);
  });

  testWidgets('lists up to three kinds and counts the hidden ones', (
    tester,
  ) async {
    final s = AppStrings.pt.alerts;
    await pump(
      tester,
      DashboardAlertsUiState(
        enabled: true,
        alerts: [
          sampleAlert(AlertKind.cpuTemperature),
          sampleAlert(AlertKind.gpuFanStopped),
          sampleAlert(AlertKind.ssdHealthCaution),
          sampleAlert(AlertKind.ssdCriticalWarning),
          sampleAlert(AlertKind.telemetryStalled),
        ],
      ),
      strings: AppStrings.pt,
    );
    expect(find.text(AppStrings.pt.alerts.cpuTemperatureTitle), findsOneWidget);
    expect(find.text(s.gpuFanStoppedTitle), findsOneWidget);
    expect(find.text(s.ssdHealthCautionTitle), findsOneWidget);
    expect(find.text(s.telemetryStalledTitle), findsNothing);
    expect(find.text(s.dashboardMore(2)), findsOneWidget);
    expect(find.bySemanticsLabel(s.activeCount(5)), findsOneWidget);
  });

  testWidgets('a row names the subject after the title', (tester) async {
    await pump(
      tester,
      DashboardAlertsUiState(
        enabled: true,
        alerts: [
          sampleAlert(AlertKind.fanStopped, subject: '2', subjectName: 'Front'),
          sampleAlert(
            AlertKind.ssdHealthBad,
            subject: 'nvme0',
            subjectName: 'Drive A',
          ),
          sampleAlert(AlertKind.cpuTemperature),
        ],
      ),
    );
    final en = AppStrings.en.alerts;
    expect(
      find.text(
        '${en.fanStoppedTitle} · ${en.fanGroup(2, 'Front')}',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(
      find.text('${en.ssdHealthBadTitle} · Drive A', findRichText: true),
      findsOneWidget,
    );
    expect(find.text(en.cpuTemperatureTitle), findsOneWidget);

    await pump(
      tester,
      DashboardAlertsUiState(
        enabled: true,
        alerts: [sampleAlert(AlertKind.deviceLost, subject: 'gpu')],
      ),
      strings: AppStrings.pt,
    );
    expect(
      find.text(
        '${AppStrings.pt.alerts.deviceLostTitle} · gpu',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('opening the card invokes the callback', (tester) async {
    var taps = 0;
    await pump(
      tester,
      const DashboardAlertsUiState(enabled: true),
      onOpen: () => taps++,
    );
    await tester.tap(find.text(AppStrings.en.alerts.dashboardTitle));
    expect(taps, 1);
  });
}
