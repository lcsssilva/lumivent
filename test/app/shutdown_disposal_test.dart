import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/fake_backend.dart';
import 'package:lumivent/app/backend/fake_scenario.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../fake_engine.dart';

void main() {
  SensorsUpdated sample(double celsius) =>
      SensorsUpdated(SensorSample(DateTime.now(), {Metrics.cpuTctl: celsius}));

  test('disposing the container cancels the engine subscriptions', () async {
    final engine = FakeEngine();
    final container = ProviderContainer(
      overrides: [engineProvider.overrideWithValue(engine)],
    );
    container.listen(monitoringProvider, (_, _) {});
    container.listen(sensorTrendProvider, (_, _) {});
    container.listen(sensorsStaleProvider, (_, _) {});
    engine.emit(sample(52));
    await Future<void>.delayed(Duration.zero);
    expect(engine.hasListeners, isTrue);

    container.dispose();
    expect(engine.hasListeners, isFalse);

    // A late event reaches nobody and does not throw.
    engine.emit(sample(60));
    await Future<void>.delayed(Duration.zero);
  });

  test('disposing the container cancels the stale timer', () {
    fakeAsync((async) {
      final engine = FakeEngine();
      final container = ProviderContainer(
        overrides: [engineProvider.overrideWithValue(engine)],
      );
      container.listen(sensorsStaleProvider, (_, _) {});
      engine.emit(sample(52));
      async.flushMicrotasks();
      expect(
        async.pendingTimers,
        isNotEmpty,
        reason: 'the sample arms the stale deadline',
      );

      container.dispose();
      expect(async.pendingTimers, isEmpty);

      // Time passing after shutdown runs nothing.
      async.elapse(const Duration(minutes: 1));
    });
  });

  test('fake backend shutdown stops its timers and the telemetry stream', () {
    fakeAsync((async) {
      final backend = FakeBackend(
        FakeScenario.allConnected,
        period: const Duration(milliseconds: 10),
      );
      var samples = 0;
      final subscription = backend.events
          .where((e) => e is SensorsUpdated)
          .listen((_) => samples++);
      async.elapse(const Duration(milliseconds: 50));
      expect(samples, greaterThan(0));

      backend.shutdown();
      async.flushMicrotasks();
      expect(
        async.pendingTimers,
        isEmpty,
        reason: 'the telemetry timer is cancelled',
      );

      final stopped = samples;
      async.elapse(const Duration(seconds: 5));
      expect(samples, stopped);
      subscription.cancel();
    });
  });
}
