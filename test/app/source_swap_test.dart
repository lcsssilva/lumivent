import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/fake_backend.dart';
import 'package:lumivent/app/backend/fake_scenario.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/features/alerts/alerts.dart';
import 'package:lumivent/core/engine/engine_api.dart';
import 'package:lumivent/core/engine/engine_command.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/dashboard/presentation/view_models/dashboard_view_model.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/fans/presentation/view_models/fans_view_model.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_component_id.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_detail_view_model.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_sensor_status.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_view_model.dart';
import 'package:lumivent/features/lighting/application/lighting_notifier.dart';
import 'package:lumivent/features/lighting/domain/hardware_mode/fan_hardware_mode.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/lighting/presentation/view_models/lighting_view_model.dart';
import 'package:lumivent/features/monitoring/application/sensors_stale_notifier.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/preferences/application/preferences_notifier.dart';
import 'package:lumivent/features/preferences/infrastructure/preferences_codec.dart';
import 'package:lumivent/features/preferences/preferences.dart';

import '../fake_engine.dart';
import '../features/fans/memory_fans_repository.dart';
import '../support/memory_alerts_repository.dart';
import '../support/memory_lighting_repository.dart';
import '../support/memory_preferences_repository.dart';
import '../support/recording_desktop_notifier.dart';
import '../support/scripted_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

/// One engine source the same Views and ViewModels run against. Adding the
/// IPC backend is one more entry in [_sources].
typedef _Source = ({
  String name,

  /// A healthy engine, or one whose CPU sensor answers an implausible value.
  EngineApi Function({bool invalidCpu}) create,

  /// Commands the engine received.
  List<EngineCommand> Function(EngineApi) commands,
});

/// Longer than any test: the simulated backend's sampling timer never fires.
const _idle = Duration(hours: 1);

final _sources = <_Source>[
  (
    name: 'scripted engine (events built directly)',
    create: ({invalidCpu = false}) => ScriptedEngine(invalidCpu: invalidCpu),
    commands: (e) => (e as FakeEngine).sent,
  ),
  (
    name: 'FakeBackend (events built through the transport models)',
    create: ({invalidCpu = false}) => FakeBackend(
      invalidCpu ? FakeScenario.invalidReading : FakeScenario.allConnected,
      period: _idle,
    ),
    commands: (e) => (e as FakeBackend).commands,
  ),
];

const _modes = [FanHardwareMode(name: 'Wave', hasSpeed: true, colorCount: 1)];

/// Everything but the engine, which is the only thing that differs between
/// sources. Fresh memory repositories for every test.
List<Override> _overrides() => [
  fansRepositoryProvider.overrideWithValue(MemoryFansRepository()),
  lightingRepositoryProvider.overrideWithValue(
    MemoryLightingRepository()..config = LightingConfig(argbOff: true),
  ),
  fanHardwareModesProvider.overrideWithValue(_modes),
  preferencesRepositoryProvider.overrideWithValue(
    MemoryPreferencesRepository(),
  ),
  alertsRepositoryProvider.overrideWithValue(MemoryAlertsRepository()),
  desktopNotifierProvider.overrideWithValue(RecordingDesktopNotifier()),
];

/// Counts the events of type [T] the source delivers.
int Function() _countOf<T extends EngineEvent>(EngineApi engine) {
  var count = 0;
  final sub = engine.events.listen((e) {
    if (e is T) count++;
  });
  addTearDown(sub.cancel);
  return () => count;
}

void main() {
  for (final source in _sources) {
    group(source.name, () {
      late EngineApi engine;
      late ProviderContainer container;

      Future<void> start({
        bool invalidCpu = false,
        Duration? clockAhead,
      }) async {
        engine = source.create(invalidCpu: invalidCpu);
        addTearDown(engine.shutdown);
        container = ProviderContainer(
          overrides: [
            engineProvider.overrideWithValue(engine),
            ..._overrides(),
            if (clockAhead != null)
              sensorClockProvider.overrideWithValue(
                () => DateTime.now().add(clockAhead),
              ),
          ],
        );
        addTearDown(container.dispose);
        await pumpEventQueue();
      }

      test('hardware detail shows a temperature and an RPM', () async {
        await start();
        final cpu = hardwareDetailViewModelProvider('cpu');
        final fanHub = hardwareDetailViewModelProvider('fan-hub');
        container.listen(cpu, (_, _) {});
        container.listen(fanHub, (_, _) {});
        await pumpEventQueue();

        final ui = container.read(cpu).readings!;
        expect(ui.now(Metrics.cpuTctl), closeTo(52, 1));
        expect(ui.now(Metrics.gpuJunction), closeTo(58, 6));
        expect(
          container.read(fanHub).readings!.now(Metrics.alv2Rpm(1)),
          closeTo(1100, 10),
        );
        expect(ui.history.samples, hasLength(60), reason: 'history replay');
        expect(ui.temp(Metrics.cpuTctl, AppStrings.en), matches(r'^\d+ °C$'));
        expect(ui.isInvalid(Metrics.cpuTctl), isFalse);
        expect(ui.stale, isFalse);
        expect(
          source.commands(engine).whereType<RequestSensorHistory>(),
          hasLength(1),
        );
      });

      test('hardware names an implausible reading as invalid', () async {
        await start(invalidCpu: true);
        final cpu = hardwareDetailViewModelProvider('cpu');
        container.listen(cpu, (_, _) {});
        await pumpEventQueue();

        final ui = container.read(cpu).readings!;
        expect(ui.now(Metrics.cpuTctl), isNull);
        expect(ui.isInvalid(Metrics.cpuTctl), isTrue);
        expect(
          ui.temp(Metrics.cpuTctl, AppStrings.en),
          AppStrings.en.monitoring.invalidReading,
        );
        expect(
          ui.now(Metrics.cpuTccd1),
          isNotNull,
          reason: 'others stay valid',
        );
      });

      test('hardware flags old readings as stale', () async {
        await start(clockAhead: const Duration(minutes: 5));
        final cpu = hardwareDetailViewModelProvider('cpu');
        container.listen(cpu, (_, _) {});
        container.listen(hardwareViewModelProvider, (_, _) {});
        await pumpEventQueue();

        expect(container.read(cpu).readings!.stale, isTrue);
        expect(
          container.read(cpu).component!.sensors,
          HardwareSensorStatus.stale,
        );
        expect(container.read(hardwareViewModelProvider).stale, isTrue);
      });

      test(
        'the hardware list shows every component with its devices',
        () async {
          await start();
          container.listen(hardwareViewModelProvider, (_, _) {});
          await pumpEventQueue();

          final ui = container.read(hardwareViewModelProvider);
          expect(ui.components.map((c) => c.id), HardwareComponentId.values);
          final byId = {for (final c in ui.components) c.id: c};
          expect(
            byId[HardwareComponentId.cpu]!.sensors,
            HardwareSensorStatus.live,
          );
          expect(byId[HardwareComponentId.gpu]!.devicesKnown, isTrue);
          expect(byId[HardwareComponentId.gpu]!.devices, hasLength(1));
          expect(byId[HardwareComponentId.fanHub]!.devices, hasLength(1));
          expect(byId[HardwareComponentId.memory]!.devices, isNotEmpty);
          expect(
            byId[HardwareComponentId.motherboard]!.deviceStatus,
            DeviceStatus.ok,
          );
        },
      );

      test('hardware detail reports the lighting outputs', () async {
        await start();
        final board = hardwareDetailViewModelProvider('motherboard');
        container.listen(board, (_, _) {});
        await pumpEventQueue();

        final outputs = container.read(board).outputs;
        expect(outputs.known, isTrue);
        expect(outputs.outputs, isNotEmpty);
      });

      test('the dashboard summarizes every section', () async {
        await start();
        container.listen(dashboardViewModelProvider, (_, _) {});
        await pumpEventQueue();

        final ui = container.read(dashboardViewModelProvider);
        expect(ui.status.hasSample, isTrue);
        expect(ui.status.stale, isFalse);
        expect(ui.status.deviceCount, 4);
        expect(ui.status.problemCount, 0);
        expect(ui.cpu.temp.value, closeTo(52, 1));
        expect(ui.cpu.tempSeries, hasLength(greaterThan(1)));
        expect(ui.gpu.junction.value, closeTo(58, 6));
        expect(ui.cooling.groups.map((g) => g.group), contains(1));
        expect(
          ui.cooling.groups.firstWhere((g) => g.group == 1).rpm.value,
          closeTo(1100, 10),
        );
        expect(ui.cooling.hubOk, isTrue);
        expect(ui.lighting.hasStatus, isTrue);
        expect(ui.lighting.total, greaterThan(0));
        expect(ui.lighting.available, ui.lighting.total);
      });

      test('the dashboard names an implausible reading as invalid', () async {
        await start(invalidCpu: true);
        container.listen(dashboardViewModelProvider, (_, _) {});
        await pumpEventQueue();

        final ui = container.read(dashboardViewModelProvider);
        expect(ui.cpu.temp.invalid, isTrue);
        expect(ui.cpu.temp.value, isNull);
        expect(ui.cpu.tempText(AppStrings.en), 'invalid');
        expect(ui.gpu.junction.invalid, isFalse, reason: 'others stay valid');
      });

      test('the dashboard flags old readings as stale', () async {
        await start(clockAhead: const Duration(minutes: 5));
        container.listen(dashboardViewModelProvider, (_, _) {});
        await pumpEventQueue();

        final ui = container.read(dashboardViewModelProvider);
        expect(ui.status.stale, isTrue);
        expect(ui.cpu.stale, isTrue);
      });

      test('fans report the group status and send config changes', () async {
        await start();
        container.listen(fansViewModelProvider, (_, _) {});
        await pumpEventQueue();

        final ui = container.read(fansViewModelProvider);
        expect(ui.hubOk, isTrue);
        expect(ui.selectedIndex, 1);
        final status = ui.groupStatus!;
        expect(status.group, 1);
        expect(status.temp, 53);
        expect(status.targetRpm, 1100);
        expect(status.duty, 75);
        expect(status.failsafe, isFalse);
        expect(ui.rpm, closeTo(1100, 10));

        final cycles = _countOf<FansStatus>(engine);
        container.read(fansViewModelProvider.notifier).setSize(FanSize.mm140);
        expect(
          source.commands(engine).whereType<SetFansConfig>().single,
          isA<SetFansConfig>().having(
            (c) => c.config[1].size,
            'size of the selected group',
            FanSize.mm140,
          ),
        );
        await pumpEventQueue();
        expect(cycles(), 1, reason: 'the source answers with a fresh status');
        expect(container.read(fansViewModelProvider).hubOk, isTrue);
        expect(
          container.read(fansViewModelProvider).hubControlsEnabled,
          isTrue,
          reason: 'a hub that answers keeps the controls on in either source',
        );
      });

      test('lighting shows the output status of every device', () async {
        await start();
        container.listen(lightingViewModelProvider, (_, _) {});
        await pumpEventQueue();

        final status = container.read(lightingViewModelProvider).status!;
        expect(status.devices.keys, containsAll(LightDeviceId.values));
        expect(
          status.devices.values.map((s) => s.state),
          everyElement(LightOutputState.ok),
        );

        final updates = _countOf<LightingStatus>(engine);
        container.read(lightingViewModelProvider.notifier).turnArgbOn();
        expect(
          source.commands(engine).whereType<SetArgbOff>().single.off,
          isFalse,
        );
        await pumpEventQueue();
        expect(updates(), 1, reason: 'the source reports the new status');
        expect(
          container.read(lightingViewModelProvider).config.argbOff,
          isFalse,
        );
      });

      test(
        'devices lists the detected devices and rescans on demand',
        () async {
          await start();
          container.listen(devicesProvider, (_, _) {});
          await pumpEventQueue();

          final snapshot = container.read(devicesProvider)!;
          expect(snapshot.devices, hasLength(4));
          expect(
            snapshot.devices.map((d) => d.status),
            everyElement(DeviceStatus.ok),
          );
          expect(
            snapshot.devices.map((d) => d.kind),
            containsAll([DeviceKind.fans, DeviceKind.gpu, DeviceKind.memory]),
          );

          final scans = _countOf<DevicesChanged>(engine);
          container.read(devicesProvider.notifier).rescan();
          expect(
            source.commands(engine).whereType<RescanDevices>(),
            hasLength(1),
          );
          await pumpEventQueue();
          expect(scans(), 1, reason: 'the source answers with a new scan');
          expect(container.read(devicesProvider)!.devices, hasLength(4));
        },
      );

      group('app shell', () {
        late Directory tmp;

        setUp(
          () => tmp = Directory.systemTemp.createTempSync('lumivent-swap-'),
        );
        tearDown(() => tmp.deleteSync(recursive: true));

        testWidgets('renders the dashboard in English', (tester) async {
          tester.view.physicalSize = const Size(1400, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          final store = await tester.runAsync(() async {
            final store = await ConfigStore.open(tmp);
            await store.saveSection(
              'preferences',
              encodePreferences(const Preferences(language: AppLanguage.en)),
            );
            return store;
          });
          final engine = source.create();
          final shell = appContainer(store!, engine, FakeAutostart());
          addTearDown(() => tester.runAsync(engine.shutdown));
          addTearDown(shell.dispose);

          await tester.pumpWidget(
            UncontrolledProviderScope(container: shell, child: const WeApp()),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          expect(
            find.text(AppStrings.en.monitoring.invalidReading),
            findsNothing,
          );
          expect(find.textContaining(RegExp(r'^\d+ °C$')), findsWidgets);
          expect(find.textContaining(' RPM'), findsWidgets);

          // Unmount before the providers are disposed.
          await tester.pumpWidget(const SizedBox());
        });
      });
    });
  }
}
