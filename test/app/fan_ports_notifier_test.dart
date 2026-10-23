import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/fan_ports/fan_port_change.dart';
import 'package:lumivent/app/fan_ports/fan_port_detection.dart';
import 'package:lumivent/app/fan_ports/fan_ports_notifier.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  late Directory tmp;
  late ConfigStore store;
  late FakeEngine engine;
  late ProviderContainer container;
  final changes = <FanPortChange?>[];

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-fan-ports-');
    store = await ConfigStore.open(tmp);
    engine = FakeEngine();
    container = appContainer(store, engine, FakeAutostart());
    changes.clear();
    container.listen(fanPortsProvider, (_, c) => changes.add(c));
  });
  tearDown(() async {
    container.dispose();
    await store.flush();
    tmp.deleteSync(recursive: true);
  });

  /// [n] sensor readings with [rpm] per hub port, the fan loop driving
  /// every port.
  Future<void> spin(List<double> rpm, {int n = fanPortConfirmReadings}) async {
    engine.emit(
      FansStatus([
        for (var g = 0; g < 4; g++) FanGroupStatus(group: g, duty: 50),
      ], hubOk: true),
    );
    for (var i = 0; i < n; i++) {
      engine.emit(
        SensorsUpdated(
          SensorSample(DateTime(2026, 10, 23, 12, 0, i), {
            for (final (g, v) in rpm.indexed) Metrics.alv2Rpm(g): v,
          }),
        ),
      );
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('the settings follow the fans to another hub port', () async {
    final lighting = container.read(lightingProvider.notifier);
    lighting.update(
      (c) => c.withDevice(
        LightDeviceId.alv2Group2,
        c.device(LightDeviceId.alv2Group2).copyWith(enabled: false),
      ),
    );
    final fans = container.read(fansProvider.notifier);
    fans.updateGroup(container.read(fansProvider)[2].copyWith(name: 'Top'));

    await spin([1200, 990, 0, 1200]);

    expect(changes, [const FanPortChange(port: 0, from: 2)]);
    final cfg = container.read(lightingProvider);
    expect(cfg.alv2Ports, [0, 1, 3]);
    expect(cfg.device(LightDeviceId.alv2Group0).enabled, isFalse);
    expect(cfg.fanQuantity, [3, 3, 0, 1]);
    expect(container.read(fansProvider)[0].name, 'Top');
    // The move is sent to the engine and decided once.
    expect(engine.sent.whereType<SetFansConfig>(), isNotEmpty);
    await spin([1200, 990, 0, 1200]);
    expect(changes, hasLength(1));
  });

  test('a spinning port with no settings joins the others', () async {
    await spin([800, 990, 1200, 1200]);
    expect(changes, [const FanPortChange(port: 0)]);
    expect(container.read(lightingProvider).alv2Ports, [0, 1, 2, 3]);
    expect(container.read(fansProvider)[0].name, isEmpty);
  });

  test('a short reading changes nothing', () async {
    await spin([1200, 990, 0, 1200], n: fanPortConfirmReadings - 1);
    expect(changes, isEmpty);
    expect(
      container.read(lightingProvider).alv2Ports,
      LightingConfig.defaultAlv2Ports,
    );
  });
}
