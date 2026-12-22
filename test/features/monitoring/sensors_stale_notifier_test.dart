import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/monitoring/application/sensors_stale_notifier.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../../fake_engine.dart';

void main() {
  const staleAfter = Duration(milliseconds: 40);
  late FakeEngine engine;
  late DateTime now;
  late ProviderContainer container;
  late List<bool> changes;

  setUp(() {
    engine = FakeEngine();
    now = DateTime(2026, 12, 10, 12);
    changes = [];
    container = ProviderContainer(
      overrides: [
        engineProvider.overrideWithValue(engine),
        sensorClockProvider.overrideWithValue(() => now),
        sensorStaleAfterProvider.overrideWithValue(staleAfter),
      ],
    );
    addTearDown(container.dispose);
    container.listen(
      sensorsStaleProvider,
      (_, stale) => changes.add(stale),
      fireImmediately: false,
    );
  });

  Future<void> emitSample(DateTime at) async {
    engine.emit(SensorsUpdated(SensorSample(at, {Metrics.cpuTctl: 50})));
    await Future<void>.delayed(Duration.zero);
  }

  test('the default threshold is three sampling periods', () {
    expect(sensorStaleAfter, sensorSamplePeriod * 3);
  });

  test('before the first sample nothing is stale', () {
    expect(container.read(sensorsStaleProvider), isFalse);
  });

  test(
    'a fresh sample is current and turns stale without new events',
    () async {
      await emitSample(now);
      expect(container.read(sensorsStaleProvider), isFalse);

      now = now.add(const Duration(seconds: 1));
      await Future<void>.delayed(staleAfter * 2);
      expect(container.read(sensorsStaleProvider), isTrue);
      expect(changes, [true], reason: 'a single change, not one per tick');
    },
  );

  test('a new sample makes the readings current again', () async {
    await emitSample(now);
    now = now.add(const Duration(seconds: 1));
    await Future<void>.delayed(staleAfter * 2);
    expect(container.read(sensorsStaleProvider), isTrue);

    await emitSample(now);
    expect(container.read(sensorsStaleProvider), isFalse);
    expect(changes, [true, false]);
  });

  test('a sample that is already old is stale at once', () async {
    await emitSample(now.subtract(const Duration(seconds: 5)));
    expect(container.read(sensorsStaleProvider), isTrue);
  });

  test('continuous sampling never turns stale', () async {
    for (var i = 0; i < 5; i++) {
      await emitSample(now);
      await Future<void>.delayed(staleAfter ~/ 4);
    }
    expect(container.read(sensorsStaleProvider), isFalse);
    expect(changes, isEmpty);
  });
}
