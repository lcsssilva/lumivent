import 'metric_def.dart';
import 'metrics.dart';

/// Which metric ID and name each Super I/O position (it87 provides no labels)
/// has on a given motherboard.
///
/// Positions follow the protocol notes: temperatures 0–5 on IT8689E and 6–8 on
/// IT8792E; fans 0–4 on IT8689E and 5–7 on IT8792E. The reference names come
/// from the manual of one board, so they apply only when DMI reports it; any
/// other board gets neutral positional IDs that no consumer reads as a
/// component (never a pump or a CPU socket).
class BoardSensorLayout {
  const BoardSensorLayout({required this.temps, required this.fans});

  final List<MetricDef> temps;
  final List<MetricDef> fans;

  /// DMI identity of the board whose names were verified.
  static const referenceVendor = 'Gigabyte Technology Co., Ltd.';
  static const referenceName = 'B650E AORUS MASTER';

  static const reference = BoardSensorLayout(
    temps: Metrics.boardTemps,
    fans: Metrics.boardFans,
  );

  /// Neutral layout, one entry per position of the two chips.
  static final generic = BoardSensorLayout(
    temps: [
      for (var i = 1; i <= Metrics.boardTemps.length; i++)
        MetricDef('board.temp$i', 'Temperature $i', MetricUnit.celsius),
    ],
    fans: [
      for (var i = 1; i <= Metrics.boardFans.length; i++)
        MetricDef('board.fan$i', 'Fan $i', MetricUnit.rpm),
    ],
  );

  /// Reference names for the verified board, neutral names otherwise
  /// (including unknown DMI).
  static BoardSensorLayout forBoard({String? vendor, String? name}) =>
      vendor?.trim() == referenceVendor && name?.trim() == referenceName
      ? reference
      : generic;

  /// Every board temperature ID any layout can produce, for rendering what
  /// was actually seen.
  static List<MetricDef> get knownTemps => [
    ...reference.temps,
    ...generic.temps,
  ];

  static List<MetricDef> get knownFans => [...reference.fans, ...generic.fans];
}
