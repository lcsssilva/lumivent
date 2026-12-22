import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/fake_backend.dart';
import 'package:lumivent/app/backend/fake_scenario.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  test('a long fake run keeps the history bounded and memory stable', () async {
    const period = Duration(milliseconds: 2);
    final backend = FakeBackend(FakeScenario.allConnected, period: period);
    addTearDown(backend.shutdown);
    final container = ProviderContainer(
      overrides: [engineProvider.overrideWithValue(backend)],
    );
    addTearDown(container.dispose);
    container.listen(monitoringProvider, (_, _) {});

    Future<void> waitFor(bool Function() done, String what) async {
      final deadline = DateTime.now().add(const Duration(seconds: 20));
      while (!done()) {
        if (DateTime.now().isAfter(deadline)) {
          fail('timed out waiting for $what');
        }
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    // The replay fills the history to capacity; live samples then replace the
    // oldest ones.
    await waitFor(
      () =>
          container.read(monitoringProvider).history.samples.length ==
          SensorHistory.defaultCapacity,
      'a full history',
    );
    final filled = container.read(monitoringProvider).history;
    final oldest = filled.samples.first.at;

    var live = 0;
    final liveSamples = backend.events
        .where((e) => e is SensorsUpdated)
        .listen((_) => live++);
    addTearDown(liveSamples.cancel);

    final rssBefore = ProcessInfo.currentRss;
    const extra = 600;
    await waitFor(() => live >= extra, '$extra live samples');

    final history = container.read(monitoringProvider).history;
    expect(history.samples, hasLength(SensorHistory.defaultCapacity));
    expect(history.latest, same(history.samples.last));
    expect(
      history.samples.first.at.isAfter(oldest),
      isTrue,
      reason: 'the oldest sample was dropped to keep the capacity',
    );

    final growth = ProcessInfo.currentRss - rssBefore;
    expect(
      growth,
      lessThan(64 * 1024 * 1024),
      reason: 'keeping $extra samples grew RSS by $growth bytes',
    );

    await backend.shutdown();
    final frozen = container.read(monitoringProvider).history.latest?.at;
    await Future<void>.delayed(period * 10);
    expect(
      container.read(monitoringProvider).history.latest?.at,
      frozen,
      reason: 'shutdown stops the telemetry timer',
    );
  });
}
