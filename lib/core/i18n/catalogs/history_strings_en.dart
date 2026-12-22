import 'history_strings.dart';

class HistoryStringsEn extends HistoryStrings {
  const HistoryStringsEn();

  @override
  String get memoryOnlyNote =>
      'History is kept only in memory: up to the last hour since the app '
      'started. Nothing is saved to disk.';
  @override
  String get rangeLabel => 'Period';
  @override
  String get range5Minutes => '5 min';
  @override
  String get range15Minutes => '15 min';
  @override
  String get range1Hour => '1 h';

  @override
  String get loading => 'Waiting for the history…';
  @override
  String get emptyTitle => 'No history yet';
  @override
  String get emptyBody =>
      'Readings appear here as soon as the sensors are sampled.';

  @override
  String get current => 'Now';
  @override
  String get minimum => 'Min';
  @override
  String get average => 'Avg';
  @override
  String get maximum => 'Max';
  @override
  String chartDescription(String metric, String range) =>
      '$metric over the last $range: minimum to maximum band with the average '
      'line';

  @override
  String get cpuTctl => 'Temperature (Tctl)';
  @override
  String get cpuCcd1 => 'CCD 1 temperature';
  @override
  String get clock => 'Clock';
  @override
  String get usage => 'Usage';
  @override
  String get gpuEdge => 'Edge temperature';
  @override
  String get gpuJunction => 'Junction temperature';
  @override
  String get gpuMemory => 'Memory temperature';
  @override
  String get gpuFan => 'Fan';
  @override
  String get gpuPower => 'Power';
  @override
  String get videoMemoryUsed => 'Video memory in use';
  @override
  String get memoryUsed => 'Memory in use';
  @override
  String dimmTemperature(int slot) => 'Module $slot temperature';
  @override
  String ssdTemperature(String controller) => 'Temperature ($controller)';
}
