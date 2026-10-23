// Which AL V2 hub ports have fans, from the tachometers.
//
// The hub reports one RPM per port and nothing about what is plugged in, so a
// spinning port is the only reliable sign of fans. A port the app knows is
// never dropped only because it reads 0: a fan stopped by its curve
// (start/stop) reads 0 too. It is dropped only when its fans show up on
// another port.

import 'fan_port_change.dart';

/// Consecutive readings (1 per second) a port must hold before it counts:
/// the RPM source averages its last 4 readings, so an unplugged chain takes
/// a few seconds to reach 0 and a new one to settle.
const fanPortConfirmReadings = 5;

/// Change of the hub ports with fans, or `null` when there is none.
///
/// [ports] are the ports the app knows to have fans. [rpm] holds the recent
/// readings of each port (index = port, oldest to newest, `null` = no
/// reading). [driven] are the ports the fan loop is driving above the stop
/// duty: only those can be told apart from a fan stopped on purpose.
///
/// A new port spinning for [fanPortConfirmReadings] readings is reported.
/// When exactly one known port stayed at 0 rpm for as long while driven, the
/// fans moved from it; when several did, the change is [ambiguous]. Ports
/// are checked in order, one change per call.
FanPortChange? detectFanPortChange({
  required List<int> ports,
  required List<List<double?>> rpm,
  required Set<int> driven,
}) {
  List<double?>? recent(int port) {
    if (port >= rpm.length) return null;
    final series = rpm[port];
    if (series.length < fanPortConfirmReadings) return null;
    return series.sublist(series.length - fanPortConfirmReadings);
  }

  bool spinning(int port) =>
      recent(port)?.every((v) => v != null && v > 0) ?? false;

  bool silent(int port) =>
      driven.contains(port) && (recent(port)?.every((v) => v == 0) ?? false);

  for (var port = 0; port < rpm.length; port++) {
    if (ports.contains(port) || !spinning(port)) continue;
    final missing = [
      for (final p in ports)
        if (silent(p)) p,
    ];
    return switch (missing) {
      [final from] => FanPortChange(port: port, from: from),
      [] => FanPortChange(port: port),
      _ => FanPortChange(port: port, ambiguous: true),
    };
  }
  return null;
}
