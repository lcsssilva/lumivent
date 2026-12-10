import '../../core/backend/fan_group_telemetry.dart';
import '../../core/backend/fans_telemetry.dart';
import '../../features/fans/fans.dart';

// The only place where fan telemetry (`core/backend`) and the fans events meet.

/// The `FansStatus` event for [telemetry].
FansStatus fansStatusFrom(FansTelemetry telemetry) => FansStatus(
  [
    for (final group in telemetry.groups)
      FanGroupStatus(
        group: group.group,
        temp: group.temperature,
        rawTemp: group.rawTemperature,
        targetRpm: group.targetRpm,
        duty: group.duty,
        failsafe: group.failsafe,
      ),
  ],
  hubOk: telemetry.hubOk,
  syncOff: telemetry.syncOff,
);

/// The transport telemetry of a `FansStatus` event.
FansTelemetry fansTelemetryOf(FansStatus status) => FansTelemetry(
  groups: [
    for (final group in status.groups)
      FanGroupTelemetry(
        group: group.group,
        temperature: group.temp,
        rawTemperature: group.rawTemp,
        targetRpm: group.targetRpm,
        duty: group.duty,
        failsafe: group.failsafe,
      ),
  ],
  hubOk: status.hubOk,
  syncOff: status.syncOff,
);
