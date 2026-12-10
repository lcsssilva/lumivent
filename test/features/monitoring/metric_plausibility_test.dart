import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/monitoring/domain/board_sensor_layout.dart';
import 'package:lumivent/features/monitoring/domain/metric_plausibility.dart';
import 'package:lumivent/features/monitoring/domain/metrics.dart';
import 'package:lumivent/features/monitoring/domain/sensor_history.dart';
import 'package:lumivent/features/monitoring/domain/sensor_sample.dart';

void main() {
  group('plausible ranges', () {
    test('each unit accepts its bounds and rejects what is outside', () {
      const cases = {
        MetricUnit.celsius: (-40.0, 150.0),
        MetricUnit.percent: (0.0, 100.0),
        MetricUnit.rpm: (0.0, 30000.0),
        MetricUnit.megahertz: (0.0, 10000.0),
        MetricUnit.watts: (0.0, 2000.0),
      };
      for (final MapEntry(key: unit, value: (min, max)) in cases.entries) {
        expect(unit.isPlausible(min), isTrue, reason: '$unit min');
        expect(unit.isPlausible(max), isTrue, reason: '$unit max');
        expect(unit.isPlausible(min - 1), isFalse, reason: '$unit below');
        expect(unit.isPlausible(max + 1), isFalse, reason: '$unit above');
      }
    });

    test('bytes have no upper bound but are never negative', () {
      expect(MetricUnit.bytes.isPlausible(0), isTrue);
      expect(MetricUnit.bytes.isPlausible(32 * 1073741824.0), isTrue);
      expect(MetricUnit.bytes.isPlausible(-1), isFalse);
    });

    test('NaN and infinite values are never plausible', () {
      for (final unit in MetricUnit.values) {
        expect(unit.isPlausible(double.nan), isFalse, reason: '$unit');
        expect(unit.isPlausible(double.infinity), isFalse, reason: '$unit');
        expect(
          unit.isPlausible(double.negativeInfinity),
          isFalse,
          reason: '$unit',
        );
      }
    });

    test('a hot CPU and a stopped fan are plausible', () {
      expect(MetricUnit.celsius.isPlausible(105), isTrue);
      expect(MetricUnit.rpm.isPlausible(0), isTrue);
    });
  });

  group('Metrics.unitOf', () {
    test('knows the unit of every defined metric', () {
      expect(Metrics.unitOf(Metrics.cpuTctl), MetricUnit.celsius);
      expect(Metrics.unitOf(Metrics.cpuClock), MetricUnit.megahertz);
      expect(Metrics.unitOf(Metrics.gpuUsage), MetricUnit.percent);
      expect(Metrics.unitOf(Metrics.gpuFan), MetricUnit.rpm);
      expect(Metrics.unitOf(Metrics.gpuPower), MetricUnit.watts);
      expect(Metrics.unitOf(Metrics.memUsed), MetricUnit.bytes);
      expect(Metrics.unitOf(Metrics.gpuVramTotal), MetricUnit.bytes);
      expect(Metrics.unitOf(Metrics.dimmTemp(1)), MetricUnit.celsius);
      expect(Metrics.unitOf(Metrics.alv2Rpm(2)), MetricUnit.rpm);
      expect(Metrics.unitOf(Metrics.ssdTemp('nvme0')), MetricUnit.celsius);
      expect(Metrics.unitOf('unknown.metric'), isNull);
    });

    test('agrees with every declared board metric definition', () {
      final defs = [
        ...Metrics.boardTemps,
        ...Metrics.boardFans,
        ...BoardSensorLayout.knownTemps,
        ...BoardSensorLayout.knownFans,
      ];
      for (final d in defs) {
        expect(Metrics.unitOf(d.id), d.unit, reason: d.id);
      }
    });
  });

  group('SensorSample.checked', () {
    final at = DateTime(2026);

    test('keeps plausible values and moves the others to invalid', () {
      final sample = SensorSample.checked(at, {
        Metrics.cpuTctl: 255,
        Metrics.gpuJunction: -100,
        Metrics.gpuFan: 1e9,
        Metrics.cpuUsage: 140,
        Metrics.cpuClock: double.nan,
        Metrics.gpuEdge: 61,
        Metrics.gpuPower: 0,
      });
      expect(sample.values, {Metrics.gpuEdge: 61, Metrics.gpuPower: 0});
      expect(sample.invalid, {
        Metrics.cpuTctl,
        Metrics.gpuJunction,
        Metrics.gpuFan,
        Metrics.cpuUsage,
        Metrics.cpuClock,
      });
      expect(sample[Metrics.cpuTctl], isNull);
      expect(sample.isInvalid(Metrics.cpuTctl), isTrue);
      expect(sample.isInvalid(Metrics.gpuEdge), isFalse);
    });

    test('a missing metric is neither a value nor invalid', () {
      final sample = SensorSample.checked(at, {Metrics.gpuEdge: 50});
      expect(sample[Metrics.cpuTctl], isNull);
      expect(sample.isInvalid(Metrics.cpuTctl), isFalse);
    });

    test('a metric the backend flagged is invalid even with a value', () {
      final sample = SensorSample.checked(
        at,
        {Metrics.cpuTctl: 60},
        alsoInvalid: [Metrics.cpuTctl],
      );
      expect(sample[Metrics.cpuTctl], isNull);
      expect(sample.isInvalid(Metrics.cpuTctl), isTrue);
    });

    test('an unknown metric only has to be finite', () {
      final sample = SensorSample.checked(at, {
        'x': 1e12,
        'y': double.infinity,
      });
      expect(sample['x'], 1e12);
      expect(sample.isInvalid('y'), isTrue);
    });
  });

  test('history never charts an invalid value but remembers it was seen', () {
    final history = SensorHistory.from([
      SensorSample.checked(DateTime(2026), {Metrics.cpuTctl: 255}),
      SensorSample.checked(DateTime(2026), {Metrics.cpuTctl: 55}),
    ]);
    expect(history.series(Metrics.cpuTctl), [null, 55]);
    expect(history.seen(Metrics.cpuTctl), isTrue);
    expect(history.everPositive(Metrics.cpuTctl), isTrue);
    expect(
      SensorHistory.from([
        SensorSample.checked(DateTime(2026), {Metrics.gpuFan: 1e9}),
      ]).everPositive(Metrics.gpuFan),
      isFalse,
    );
  });
}
