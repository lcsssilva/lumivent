import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/fans_mapping.dart';
import 'package:lumivent/core/backend/fan_group_telemetry.dart';
import 'package:lumivent/core/backend/fans_telemetry.dart';
import 'package:lumivent/features/fans/fans.dart';

void main() {
  test('telemetry becomes a FansStatus field by field', () {
    final status = fansStatusFrom(
      const FansTelemetry(
        hubOk: false,
        syncOff: true,
        groups: [
          FanGroupTelemetry(
            group: 2,
            temperature: 50.5,
            rawTemperature: 51,
            targetRpm: 1300,
            duty: 80,
            failsafe: true,
          ),
          FanGroupTelemetry(group: 3),
        ],
      ),
    );
    expect(status.hubOk, isFalse);
    expect(status.syncOff, isTrue);
    final first = status.groups[0];
    expect(first.group, 2);
    expect(first.temp, 50.5);
    expect(first.rawTemp, 51);
    expect(first.targetRpm, 1300);
    expect(first.duty, 80);
    expect(first.failsafe, isTrue);
    final second = status.groups[1];
    expect(second.temp, isNull);
    expect(second.rawTemp, isNull);
    expect(second.targetRpm, isNull);
    expect(second.duty, isNull);
    expect(second.failsafe, isFalse);
  });

  test('a FansStatus survives the trip through the transport model', () {
    const original = FansStatus(
      [
        FanGroupStatus(
          group: 1,
          temp: 40,
          rawTemp: 41,
          targetRpm: 900,
          duty: 60,
        ),
        FanGroupStatus(group: 2, failsafe: true),
      ],
      hubOk: true,
      syncOff: true,
    );
    final back = fansStatusFrom(fansTelemetryOf(original));
    expect(back.hubOk, original.hubOk);
    expect(back.syncOff, original.syncOff);
    expect(back.groups, hasLength(2));
    for (var i = 0; i < 2; i++) {
      final a = original.groups[i];
      final b = back.groups[i];
      expect(
        [b.group, b.temp, b.rawTemp, b.targetRpm, b.duty, b.failsafe],
        [a.group, a.temp, a.rawTemp, a.targetRpm, a.duty, a.failsafe],
      );
    }
  });
}
