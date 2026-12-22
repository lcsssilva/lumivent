import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/engine/engine_provider.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

import '../../fake_engine.dart';

void main() {
  late FakeEngine engine;
  late ProviderContainer container;

  setUp(() {
    engine = FakeEngine();
    container = ProviderContainer(
      overrides: [engineProvider.overrideWithValue(engine)],
    );
    addTearDown(container.dispose);
  });

  SensorSample at(int seconds, double tctl) => SensorSample(
    DateTime.utc(2026).add(Duration(seconds: seconds)),
    {Metrics.cpuTctl: tctl},
  );

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('requests the trend once and is empty until the replay', () {
    expect(container.read(sensorTrendProvider), isNull);
    container.read(sensorTrendProvider);
    expect(engine.sent.whereType<RequestSensorTrend>(), hasLength(1));
  });

  test('nothing is requested until a screen reads it', () {
    container.read(monitoringProvider);
    expect(engine.sent.whereType<RequestSensorTrend>(), isEmpty);
  });

  test('the replay replaces the state and live samples fold into it', () async {
    container.listen(sensorTrendProvider, (_, _) {});
    final replayed = const SensorTrend().added(at(0, 40)).added(at(10, 50));

    engine.emit(SensorTrendReplay(replayed));
    await settle();
    expect(container.read(sensorTrendProvider), replayed);

    engine.emit(SensorsUpdated(at(11, 70)));
    await settle();
    final trend = container.read(sensorTrendProvider)!;
    expect(trend.closed, replayed.closed);
    expect(trend.open!.metrics[Metrics.cpuTctl]!.max, 70);
    expect(trend, replayed.added(at(11, 70)));
  });

  test('a live sample does not rebuild the 1 Hz history consumers', () async {
    container.listen(sensorTrendProvider, (_, _) {});
    var history = 0;
    container.listen(monitoringProvider, (_, _) => history++);
    engine.emit(SensorTrendReplay(const SensorTrend()));
    await settle();
    expect(history, 0);
  });

  test(
    'samples before the replay are not kept; the replay carries them',
    () async {
      container.listen(sensorTrendProvider, (_, _) {});
      engine.emit(SensorsUpdated(at(0, 40)));
      await settle();
      expect(container.read(sensorTrendProvider), isNull);
    },
  );
}
