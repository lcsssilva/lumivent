/// History: the screen that shows minimum, average, and maximum per sensor
/// over the last minutes or hour.
abstract class HistoryStrings {
  const HistoryStrings();

  // Screen.
  String get memoryOnlyNote;
  String get rangeLabel;
  String get range5Minutes;
  String get range15Minutes;
  String get range1Hour;

  // States.
  String get loading;
  String get emptyTitle;
  String get emptyBody;

  // Columns and chart.
  String get current;
  String get minimum;
  String get average;
  String get maximum;
  String chartDescription(String metric, String range);

  // Metric names (the group card already names the component).
  String get cpuTctl;
  String get cpuCcd1;
  String get clock;
  String get usage;
  String get gpuEdge;
  String get gpuJunction;
  String get gpuMemory;
  String get gpuFan;
  String get gpuPower;
  String get videoMemoryUsed;
  String get memoryUsed;
  String dimmTemperature(int slot);
  String ssdTemperature(String controller);
}
