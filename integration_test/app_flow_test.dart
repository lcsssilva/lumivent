import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lumivent/app/backend/fake_backend.dart';
import 'package:lumivent/app/backend/fake_scenario.dart';
import 'package:lumivent/app/navigation/app_route.dart';
import 'package:lumivent/app/navigation/router.dart';
import 'package:lumivent/app/shell/views/settings_view.dart';
import 'package:lumivent/app/shell/widgets/sidebar.dart';
import 'package:lumivent/core/backend/command_result.dart';
import 'package:lumivent/core/engine/engine_api.dart';
import 'package:lumivent/core/engine/engine_command.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/features/dashboard/dashboard.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/explore/explore.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/hardware/hardware.dart';
import 'package:lumivent/features/hardware/presentation/widgets/hardware_component_row.dart';
import 'package:lumivent/features/history/history.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/profiles.dart';
import 'package:lumivent/features/system/system.dart';
import 'package:material_ui/material_ui.dart';

import '../test/fake_engine.dart';
import '../test/support/scripted_engine.dart';
import 'support/integration_app.dart';

const _hour = Duration(hours: 1);
final _en = AppStrings.en;

FakeBackend _backend(
  FakeScenario scenario, {
  Duration deliveryDelay = const Duration(milliseconds: 20),
  Duration? gpuLossDelay,
  Duration? reconnectDelay,
}) => FakeBackend(
  scenario,
  period: _hour,
  deliveryDelay: deliveryDelay,
  gpuLossDelay: gpuLossDelay,
  reconnectDelay: reconnectDelay,
);

Future<void> _tapSidebar(WidgetTester tester, String label) async {
  final target = find.descendant(
    of: find.byType(Sidebar),
    matching: find.text(label),
  );
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
}

Future<void> _wait(WidgetTester tester, [int ms = 100]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: ms));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('navigation', () {
    testWidgets('sidebar, hardware detail, back, and every destination', (
      tester,
    ) async {
      final backend = _backend(FakeScenario.allConnected);
      final app = await startIntegrationApp(tester, backend);
      final router = app.container.read(routerProvider);
      addTearDown(app.stop);

      expect(router.state.uri.path, AppRoute.dashboard.path);
      expect(find.byType(DashboardView), findsOneWidget);
      expect(
        find.text('${_en.dashboard.sensors}: ${_en.dashboard.sensorsLive}'),
        findsOneWidget,
      );
      expect(
        find.text(
          '${_en.dashboard.devices}: '
          '${_en.dashboard.devicesAllConnected(4)}',
        ),
        findsOneWidget,
      );
      expect(find.text(_en.shell.simulatedData), findsOneWidget);

      await _tapSidebar(tester, _en.shell.hardware);
      expect(router.state.uri.path, AppRoute.hardware.path);
      expect(find.byType(HardwareView), findsOneWidget);

      final cpuRow = find.descendant(
        of: find.byType(HardwareComponentRow),
        matching: find.text(_en.hardware.cpu),
      );
      await tester.tap(cpuRow);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(router.state.uri.path, '${AppRoute.hardware.path}/cpu');
      expect(find.byType(HardwareDetailView), findsOneWidget);
      expect(find.textContaining('°C'), findsWidgets);

      await tester.tap(find.text(_en.hardware.back));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(router.state.uri.path, AppRoute.hardware.path);
      expect(find.byType(HardwareView), findsOneWidget);

      await _tapSidebar(tester, _en.shell.lighting);
      expect(router.state.uri.path, AppRoute.lighting.path);
      expect(find.byType(LightingView), findsOneWidget);

      await _tapSidebar(tester, _en.shell.cooling);
      expect(router.state.uri.path, AppRoute.cooling.path);
      expect(find.byType(FansView), findsOneWidget);

      await _tapSidebar(tester, _en.shell.history);
      expect(router.state.uri.path, AppRoute.history.path);
      expect(find.byType(HistoryView), findsOneWidget);

      await _tapSidebar(tester, _en.shell.profiles);
      expect(router.state.uri.path, AppRoute.profiles.path);
      expect(find.byType(ProfilesView), findsOneWidget);

      await _tapSidebar(tester, _en.shell.alerts);
      expect(router.state.uri.path, AppRoute.alerts.path);
      expect(find.byType(AlertsView), findsOneWidget);

      await _tapSidebar(tester, _en.shell.diagnostics);
      expect(router.state.uri.path, AppRoute.diagnostics.path);
      expect(find.byType(DiagnosticsView), findsOneWidget);

      await _tapSidebar(tester, _en.shell.explore);
      expect(router.state.uri.path, AppRoute.explore.path);
      expect(find.byType(ExploreView), findsOneWidget);

      await tester.tap(find.byTooltip(_en.shell.settingsTooltip));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(router.state.uri.path, AppRoute.settings.path);
      expect(find.byType(SettingsView), findsOneWidget);
      expect(tester.takeException(), isNull);

      await app.stop();
    });

    testWidgets('an unknown hardware detail shows not found and returns', (
      tester,
    ) async {
      final backend = _backend(FakeScenario.allConnected);
      final app = await startIntegrationApp(tester, backend);
      final router = app.container.read(routerProvider);
      addTearDown(app.stop);

      router.go('${AppRoute.hardware.path}/nope');
      await _wait(tester);
      expect(find.byType(HardwareDetailView), findsOneWidget);
      expect(find.text(_en.hardware.notFoundTitle), findsOneWidget);

      await tester.tap(find.text(_en.hardware.back).first);
      await _wait(tester);
      expect(router.state.uri.path, AppRoute.hardware.path);

      await app.stop();
    });
  });

  group('commands', () {
    testWidgets('ARGB toggle, fan edit, and effects FPS reach the backend', (
      tester,
    ) async {
      final backend = _backend(FakeScenario.allConnected);
      final app = await startIntegrationApp(tester, backend);
      addTearDown(app.stop);

      expect(find.text(_en.lighting.argb), findsOneWidget);
      expect(find.text(_en.lighting.argbOff), findsNothing);
      expect(backend.commands.whereType<SetArgbOff>(), isEmpty);
      await tester.tap(find.byType(ArgbToggle));
      await _wait(tester);
      expect(backend.commands.whereType<SetArgbOff>().single.off, isTrue);
      expect(backend.results.last.command, 'setArgbOff');
      expect(backend.results.last.isOk, isTrue);
      expect(find.text(_en.lighting.argbOff), findsWidgets);
      await _wait(tester, 100);
      expect(
        backend.lastEvent<LightingStatus>()!.devices.values.every(
          (s) => s.delivery == LightOutputDelivery.sent,
        ),
        isTrue,
      );

      await _tapSidebar(tester, _en.shell.cooling);
      final startStop = find.byKey(const ValueKey('opt-startstop'));
      await tester.ensureVisible(startStop);
      await tester.pump();
      expect(tester.widget<Switch>(startStop).value, isFalse);
      final fanCommands = backend.commands.whereType<SetFansConfig>().length;
      await tester.tap(startStop);
      await _wait(tester);
      final sent = backend.commands.whereType<SetFansConfig>().toList();
      expect(sent, hasLength(fanCommands + 1));
      expect(sent.last.config.groups.where((g) => g.startStop), hasLength(1));
      expect(tester.widget<Switch>(startStop).value, isTrue);
      expect(backend.results.last.command, 'setFansConfig');
      expect(backend.results.last.isOk, isTrue);

      await tester.tap(find.byTooltip(_en.shell.settingsTooltip));
      await _wait(tester, 250);
      expect(
        backend.commands.whereType<SetLightingFps>().map((c) => c.fps),
        isNot(contains(15)),
      );
      await tester.tap(find.text('15'));
      await _wait(tester);
      expect(backend.commands.whereType<SetLightingFps>().last.fps, 15);
      expect(backend.results.last.command, 'setLightingFps');
      expect(backend.results.last.isOk, isTrue);
      expect(tester.takeException(), isNull);

      await app.stop();
    });
  });

  group('source swap', () {
    final sources =
        <
          ({
            String name,
            EngineApi Function() create,
            List<EngineCommand> Function(EngineApi) commands,
            bool simulated,
          })
        >[
          (
            name: 'FakeBackend',
            create: () => _backend(FakeScenario.allConnected),
            commands: (e) => (e as FakeBackend).commands,
            simulated: true,
          ),
          (
            name: 'ScriptedEngine',
            create: ScriptedEngine.new,
            commands: (e) => (e as FakeEngine).sent,
            simulated: false,
          ),
        ];

    for (final source in sources) {
      testWidgets('the same app flow runs over ${source.name}', (tester) async {
        final engine = source.create();
        final app = await startIntegrationApp(
          tester,
          engine,
          simulated: source.simulated,
        );
        final router = app.container.read(routerProvider);
        addTearDown(app.stop);

        expect(find.byType(DashboardView), findsOneWidget);
        expect(
          find.text('${_en.dashboard.sensors}: ${_en.dashboard.sensorsLive}'),
          findsOneWidget,
        );
        expect(
          find.text(
            '${_en.dashboard.devices}: '
            '${_en.dashboard.devicesAllConnected(4)}',
          ),
          findsOneWidget,
        );

        await _tapSidebar(tester, _en.shell.hardware);
        await tester.tap(
          find.descendant(
            of: find.byType(HardwareComponentRow),
            matching: find.text(_en.hardware.cpu),
          ),
        );
        await _wait(tester, 250);
        expect(router.state.uri.path, '${AppRoute.hardware.path}/cpu');
        expect(find.byType(HardwareDetailView), findsOneWidget);
        expect(find.textContaining('°C'), findsWidgets);

        await tester.tap(find.byType(ArgbToggle));
        await _wait(tester);
        expect(source.commands(engine).whereType<SetArgbOff>(), isNotEmpty);
        expect(tester.takeException(), isNull);

        await app.stop();
      });
    }
  });

  group('failures and recovery', () {
    testWidgets('a refused RGB command is reported and shown unavailable', (
      tester,
    ) async {
      final backend = _backend(FakeScenario.rgbCommandFailure);
      final app = await startIntegrationApp(tester, backend);
      addTearDown(app.stop);

      await tester.tap(find.byType(ArgbToggle));
      await _wait(tester);
      expect(backend.results.last.command, 'setArgbOff');
      expect(backend.results.last.error, CommandError.rejected);

      await _tapSidebar(tester, _en.shell.lighting);
      await _wait(tester, 200);
      expect(find.text(_en.lighting.unavailable), findsWidgets);
      expect(tester.takeException(), isNull);

      await app.stop();
    });

    testWidgets('a refused fan command marks the hub unavailable', (
      tester,
    ) async {
      final backend = _backend(FakeScenario.fanCommandFailure);
      final app = await startIntegrationApp(tester, backend);
      addTearDown(app.stop);

      await _tapSidebar(tester, _en.shell.cooling);
      final startStop = find.byKey(const ValueKey('opt-startstop'));
      await tester.ensureVisible(startStop);
      await tester.pump();
      await tester.tap(startStop);
      await _wait(tester);
      expect(backend.results.last.command, 'setFansConfig');
      expect(backend.results.last.error, CommandError.unavailable);
      expect(find.text(_en.fans.hubUnavailable), findsWidgets);
      expect(tester.takeException(), isNull);

      await app.stop();
    });

    testWidgets('an unavailable backend waits and times out commands', (
      tester,
    ) async {
      final backend = _backend(FakeScenario.backendUnavailable);
      final app = await startIntegrationApp(tester, backend);
      addTearDown(app.stop);

      expect(find.byType(DashboardView), findsOneWidget);
      expect(
        find.textContaining(_en.dashboard.waitingFirstReading),
        findsWidgets,
      );
      expect(
        find.text('${_en.dashboard.devices}: ${_en.shell.detecting}'),
        findsOneWidget,
      );

      await tester.tap(find.byType(ArgbToggle));
      await _wait(tester);
      expect(backend.commands.whereType<SetArgbOff>(), isNotEmpty);
      expect(backend.results.last.error, CommandError.timeout);
      expect(find.text(_en.lighting.argbOff), findsWidgets);
      expect(tester.takeException(), isNull);

      await app.stop();
    });

    testWidgets('devices recover after reconnecting', (tester) async {
      final backend = _backend(
        FakeScenario.recoveryAfterReconnect,
        reconnectDelay: const Duration(milliseconds: 200),
      );
      final app = await startIntegrationApp(tester, backend);
      addTearDown(app.stop);

      expect(
        find.text('${_en.dashboard.devices}: ${_en.dashboard.devicesNone}'),
        findsOneWidget,
      );

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await _wait(tester, 100);

      final snapshot = backend.lastEvent<DevicesChanged>()!.snapshot;
      expect(
        snapshot.devices.every((d) => d.status == DeviceStatus.ok),
        isTrue,
      );
      expect(
        find.text(
          '${_en.dashboard.devices}: '
          '${_en.dashboard.devicesAllConnected(4)}',
        ),
        findsOneWidget,
      );
      expect(
        find.text('${_en.dashboard.sensors}: ${_en.dashboard.sensorsLive}'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await app.stop();
    });

    testWidgets('a lost GPU is shown as a device needing attention', (
      tester,
    ) async {
      final backend = _backend(
        FakeScenario.deviceLost,
        gpuLossDelay: const Duration(milliseconds: 200),
      );
      final app = await startIntegrationApp(tester, backend);
      addTearDown(app.stop);

      expect(
        find.text(
          '${_en.dashboard.devices}: '
          '${_en.dashboard.devicesAllConnected(4)}',
        ),
        findsOneWidget,
      );

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await _wait(tester, 100);

      final gpu = backend
          .lastEvent<DevicesChanged>()!
          .snapshot
          .devices
          .singleWhere((d) => d.kind == DeviceKind.gpu);
      expect(gpu.status, isNot(DeviceStatus.ok));
      expect(
        find.text(
          '${_en.dashboard.devices}: '
          '${_en.dashboard.devicesNeedAttention(1, 4)}',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await app.stop();
    });
  });
}
