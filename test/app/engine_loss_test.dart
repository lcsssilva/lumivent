// A dead engine must not leave its last readings on screen as current.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/we_app.dart';
import 'package:lumivent/core/engine/engine_lost.dart';
import 'package:lumivent/core/engine/engine_state.dart';
import 'package:lumivent/core/engine/engine_state_notifier.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/fans/presentation/view_models/fans_view_model.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:material_ui/material_ui.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  late Directory tmp;
  late FakeEngine engine;
  setUp(() {
    tmp = Directory.systemTemp.createTempSync('lumivent-lost-');
    engine = FakeEngine();
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  test('fans and lighting status become unavailable', () async {
    final container = appContainer(
      await ConfigStore.open(tmp),
      engine,
      FakeAutostart(),
    );
    addTearDown(container.dispose);
    engine
      ..emit(const FansStatus([], hubOk: true))
      ..emit(const LightingStatus({}, fps: 30));
    container
      ..listen(fansStatusProvider, (_, _) {})
      ..listen(lightingStatusProvider, (_, _) {});
    expect(container.read(fansStatusProvider), isNotNull);
    expect(container.read(engineStateProvider), EngineState.running);

    engine.emit(const EngineLost());
    await pumpEventQueue();

    expect(container.read(engineStateProvider), EngineState.lost);
    expect(container.read(fansStatusProvider), isNull);
    expect(container.read(lightingStatusProvider), isNull);
  });

  test('devices stop being connected and the hub controls go off', () async {
    final container = appContainer(
      await ConfigStore.open(tmp),
      engine,
      FakeAutostart(),
    );
    addTearDown(container.dispose);
    engine
      ..emit(const FansStatus([], hubOk: true))
      ..emit(
        DevicesChanged(
          DeviceSnapshot(
            devices: const [
              DeviceInfo(
                id: 'alv2',
                kind: DeviceKind.fans,
                label: DeviceLabel.alv2Fans,
                model: 'hub',
                status: DeviceStatus.ok,
                capabilities: {DeviceCapability.fanControl},
              ),
              DeviceInfo(
                id: 'gpu',
                kind: DeviceKind.gpu,
                label: DeviceLabel.graphicsCard,
                model: 'gpu',
                status: DeviceStatus.noPermission,
              ),
            ],
            conflicts: const [],
            scannedAt: DateTime(2026, 12, 21),
          ),
        ),
      );
    container.listen(fansViewModelProvider, (_, _) {});
    expect(container.read(fansViewModelProvider).hubControlsEnabled, isTrue);

    engine.emit(const EngineLost());
    await pumpEventQueue();

    expect(container.read(devicesProvider)!.devices.map((d) => d.status), [
      DeviceStatus.unavailable,
      DeviceStatus.noPermission,
    ]);
    expect(container.read(fansViewModelProvider).hubControlsEnabled, isFalse);
  });

  test('a provider created after the loss knows about it', () async {
    final container = appContainer(
      await ConfigStore.open(tmp),
      engine,
      FakeAutostart(),
    );
    addTearDown(container.dispose);
    engine
      ..emit(const FansStatus([], hubOk: true))
      ..emit(const EngineLost());

    expect(container.read(engineStateProvider), EngineState.lost);
    expect(container.read(fansStatusProvider), isNull);
  });

  testWidgets('the shell keeps saying that the engine stopped', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = (await tester.runAsync(() => ConfigStore.open(tmp)))!;
    final container = appContainer(store, engine, FakeAutostart());
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const WeApp()),
    );
    expect(find.text(AppStrings.en.shell.engineStopped), findsNothing);

    engine.emit(const EngineLost());
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));

    expect(find.text(AppStrings.en.shell.engineStopped), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
