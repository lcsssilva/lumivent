import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/devices/devices.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';
import 'package:lumivent/features/system/presentation/view_models/diagnostics_ui_state.dart';
import 'package:lumivent/features/system/presentation/view_models/diagnostics_view_model.dart';
import 'package:lumivent/features/system/system.dart';

import '../../fake_engine.dart';
import 'diagnostics_fixtures.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;

  ProviderContainer open({bool simulated = false}) {
    engine = FakeEngine();
    container = diagnosticsContainer(engine, simulated: simulated);
    addTearDown(container.dispose);
    container.listen(diagnosticsViewModelProvider, (_, _) {});
    return container;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('the real engine is not simulated, and the first scan is pending', () {
    open();
    final ui = container.read(diagnosticsViewModelProvider);
    expect(ui.simulated, isFalse);
    expect(ui.devices, isNull);
  });

  test('the simulated engine is reported as simulated', () {
    open(simulated: true);
    expect(container.read(diagnosticsViewModelProvider).simulated, isTrue);
  });

  test(
    'telemetry is live with a fresh reading and stale with an old one',
    () async {
      open();
      engine.emit(SensorsUpdated(SensorSample(DateTime.now(), const {})));
      await settle();
      expect(container.read(diagnosticsViewModelProvider).stale, isFalse);

      engine.emit(SensorsUpdated(SensorSample(DateTime(2000), const {})));
      await settle();
      expect(container.read(diagnosticsViewModelProvider).stale, isTrue);
    },
  );

  test('environment and engine checks are kept apart', () {
    open();
    final ui = container.read(diagnosticsViewModelProvider);
    expect(ui.environmentChecks.map((c) => c.id), [
      DiagnosticId.udevRules,
      DiagnosticId.boardSensors,
    ]);
    expect(ui.engineChecks.map((c) => c.id), contains(DiagnosticId.hubRpmSync));
  });

  test('a device scan arrives in the state', () async {
    open();
    engine.emit(DevicesChanged(diagnosticsSnapshot));
    await settle();
    final devices = container.read(diagnosticsViewModelProvider).devices;
    expect(devices?.devices, hasLength(2));
    expect(devices?.conflicts, ['OpenRGB']);
  });

  test('detecting again asks the engine for a scan', () {
    open();
    container.read(diagnosticsViewModelProvider.notifier).rescanDevices();
    expect(engine.sent.whereType<RescanDevices>(), hasLength(1));
  });

  test('telemetry is waiting until the first reading arrives', () async {
    open();
    expect(
      container.read(diagnosticsViewModelProvider).telemetry,
      TelemetryState.waiting,
    );

    engine.emit(SensorsUpdated(SensorSample(DateTime.now(), const {})));
    await settle();
    expect(
      container.read(diagnosticsViewModelProvider).telemetry,
      TelemetryState.live,
    );
  });
}
