import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_component_id.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_detail_view_model.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_sensor_status.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_ui_state.dart';
import 'package:lumivent/features/hardware/presentation/view_models/hardware_view_model.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../../fake_engine.dart';
import '../dashboard/dashboard_fixtures.dart';
import 'hardware_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;

  void start() {
    engine = FakeEngine();
    container = dashboardContainer(engine);
    addTearDown(container.dispose);
  }

  Future<void> emit(Iterable<EngineEvent> events) async {
    events.forEach(engine.emit);
    await Future<void>.delayed(Duration.zero);
  }

  group('list', () {
    HardwareUiState read() => container.read(hardwareViewModelProvider);

    test('lists every component, waiting before any event', () {
      start();
      container.listen(hardwareViewModelProvider, (_, _) {});
      expect(read().components.map((c) => c.id), HardwareComponentId.values);
      expect(
        read().components.every(
          (c) => c.sensors == HardwareSensorStatus.waiting,
        ),
        isTrue,
      );
      expect(read().components.every((c) => !c.devicesKnown), isTrue);
      expect(read().conflicts, isEmpty);
    });

    test(
      'sensors and devices fill their own parts of each component',
      () async {
        start();
        container.listen(hardwareViewModelProvider, (_, _) {});
        await emit([
          sensorsUpdate(healthyReading),
          scanOf(
            [
              deviceOf(DeviceKind.fans),
              deviceOf(
                DeviceKind.motherboard,
                status: DeviceStatus.noPermission,
              ),
              deviceOf(DeviceKind.gpu, status: DeviceStatus.missing),
            ],
            conflicts: const ['OpenRGB'],
          ),
        ]);
        final byId = {for (final c in read().components) c.id: c};

        expect(
          byId[HardwareComponentId.cpu]!.sensors,
          HardwareSensorStatus.live,
        );
        expect(
          byId[HardwareComponentId.motherboard]!.deviceStatus,
          DeviceStatus.noPermission,
        );
        expect(
          byId[HardwareComponentId.motherboard]!.sensors,
          HardwareSensorStatus.live,
          reason: 'board.fan.cpu was read although the RGB device is blocked',
        );
        expect(
          byId[HardwareComponentId.gpu]!.deviceStatus,
          DeviceStatus.missing,
        );
        expect(byId[HardwareComponentId.fanHub]!.deviceStatus, DeviceStatus.ok);
        expect(byId[HardwareComponentId.memory]!.devices, isEmpty);
        expect(byId[HardwareComponentId.memory]!.devicesKnown, isTrue);
        expect(
          byId[HardwareComponentId.storage]!.sensors,
          HardwareSensorStatus.waiting,
        );
        expect(read().conflicts, ['OpenRGB']);
      },
    );

    test('old samples make the sensors stale', () async {
      start();
      container.listen(hardwareViewModelProvider, (_, _) {});
      await emit([sensorsUpdate(healthyReading, at: DateTime(2026))]);
      expect(read().stale, isTrue);
      expect(read().components.first.sensors, HardwareSensorStatus.stale);
    });

    test(
      'a reading that changes no component keeps the others equal',
      () async {
        start();
        container.listen(hardwareViewModelProvider, (_, _) {});
        await emit([sensorsUpdate(healthyReading)]);
        final before = read().components;
        await emit([
          sensorsUpdate({...healthyReading, Metrics.cpuTctl: 70}),
        ]);
        expect(read().components, before, reason: 'the row state is unchanged');
      },
    );
  });

  group('detail', () {
    test('an unknown id is not found, with no sections', () {
      start();
      final provider = hardwareDetailViewModelProvider('bogus');
      container.listen(provider, (_, _) {});
      final ui = container.read(provider);
      expect(ui.found, isFalse);
      expect(ui.slug, 'bogus');
      expect(ui.component, isNull);
      expect(ui.readings, isNull);
    });

    test('a component carries its readings and unit', () async {
      start();
      final provider = hardwareDetailViewModelProvider('gpu');
      container.listen(provider, (_, _) {});
      await emit([sensorsUpdate(healthyReading)]);
      final ui = container.read(provider);
      expect(ui.found, isTrue);
      expect(ui.component!.id, HardwareComponentId.gpu);
      expect(ui.readings!.now(Metrics.gpuJunction), 61);
      expect(ui.readings!.stale, isFalse);
    });

    test('RGB components show the output status of their devices', () async {
      start();
      final provider = hardwareDetailViewModelProvider('motherboard');
      container.listen(provider, (_, _) {});
      expect(container.read(provider).outputs.known, isFalse);
      await emit([
        lightingUpdate({
          LightDeviceId.chassis: LightOutputState.ok,
          LightDeviceId.motherboard: LightOutputState.unavailable,
          LightDeviceId.gpu: LightOutputState.ok,
        }),
      ]);
      final outputs = container.read(provider).outputs;
      expect(outputs.known, isTrue);
      expect(outputs.outputs.map((o) => o.device), [
        LightDeviceId.chassis,
        LightDeviceId.motherboard,
      ]);
      expect(outputs.outputs.last.state, LightOutputState.unavailable);
    });

    test('sensor-only components have no outputs', () async {
      start();
      final provider = hardwareDetailViewModelProvider('cpu');
      container.listen(provider, (_, _) {});
      await emit([
        lightingUpdate({LightDeviceId.gpu: LightOutputState.ok}),
      ]);
      expect(container.read(provider).outputs.known, isFalse);
      expect(container.read(provider).outputs.outputs, isEmpty);
    });
  });
}
