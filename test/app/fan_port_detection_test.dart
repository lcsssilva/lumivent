import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/fan_ports/fan_port_change.dart';
import 'package:lumivent/app/fan_ports/fan_port_detection.dart';

/// [n] readings of [value] rpm.
List<double?> readings(double? value, [int n = fanPortConfirmReadings]) =>
    List.filled(n, value);

void main() {
  test('fans that left a driven port for a new one moved', () {
    // This machine on 2026-10-23: the top chain went from port 2 to port 0.
    final change = detectFanPortChange(
      ports: [1, 2, 3],
      rpm: [readings(1200), readings(990), readings(0), readings(1200)],
      driven: {0, 1, 2, 3},
    );
    expect(change, const FanPortChange(port: 0, from: 2));
    expect(change!.moved, isTrue);
  });

  test('a new port with every known port spinning is added', () {
    expect(
      detectFanPortChange(
        ports: [1, 2, 3],
        rpm: [readings(800), readings(990), readings(1200), readings(1200)],
        driven: {0, 1, 2, 3},
      ),
      const FanPortChange(port: 0),
    );
  });

  test('a fan stopped by its curve is not taken for a moved chain', () {
    // Port 2 reads 0 because the fan loop sent the stop duty.
    expect(
      detectFanPortChange(
        ports: [1, 2, 3],
        rpm: [readings(1200), readings(990), readings(0), readings(1200)],
        driven: {0, 1, 3},
      ),
      const FanPortChange(port: 0),
    );
  });

  test('several silent ports make the change ambiguous', () {
    expect(
      detectFanPortChange(
        ports: [1, 2, 3],
        rpm: [readings(1200), readings(0), readings(0), readings(1200)],
        driven: {0, 1, 2, 3},
      ),
      const FanPortChange(port: 0, ambiguous: true),
    );
  });

  test('nothing changes until the readings settle', () {
    // Too few readings, a dip in the new port, or a missing reading.
    for (final rpm in [
      [readings(1200, 4), readings(990), readings(0), readings(1200)],
      [
        [...readings(1200, 4), 0.0],
        readings(990),
        readings(0),
        readings(1200),
      ],
      [
        [...readings(1200, 4), null],
        readings(990),
        readings(0),
        readings(1200),
      ],
    ]) {
      expect(
        detectFanPortChange(ports: [1, 2, 3], rpm: rpm, driven: {0, 1, 2, 3}),
        isNull,
      );
    }
    // A silent port that had a reading missing does not count as moved.
    expect(
      detectFanPortChange(
        ports: [1, 2, 3],
        rpm: [
          readings(1200),
          readings(990),
          [...readings(0.0, 4), null],
          readings(1200),
        ],
        driven: {0, 1, 2, 3},
      ),
      const FanPortChange(port: 0),
    );
  });

  test('known ports and silent unknown ports are no change', () {
    expect(
      detectFanPortChange(
        ports: [1, 2, 3],
        rpm: [readings(0), readings(990), readings(0), readings(1200)],
        driven: {0, 1, 2, 3},
      ),
      isNull,
    );
  });
}
