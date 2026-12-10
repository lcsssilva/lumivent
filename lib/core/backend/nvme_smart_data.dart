/// Fields of the NVMe SMART/Health log (Log Page 02h).
class NvmeSmartData {
  const NvmeSmartData({
    required this.criticalWarning,
    required this.compositeKelvin,
    required this.availableSpare,
    required this.availableSpareThreshold,
    required this.percentageUsed,
    required this.dataUnitsRead,
    required this.dataUnitsWritten,
    required this.hostReadCommands,
    required this.hostWriteCommands,
    required this.controllerBusyMinutes,
    required this.powerCycles,
    required this.powerOnHours,
    required this.unsafeShutdowns,
    required this.mediaErrors,
    required this.errorLogEntries,
    required this.warningTempMinutes,
    required this.criticalTempMinutes,
    required this.sensorsKelvin,
  });

  final int criticalWarning;
  final int compositeKelvin;
  final int availableSpare;
  final int availableSpareThreshold;
  final int percentageUsed;
  final int dataUnitsRead;
  final int dataUnitsWritten;
  final int hostReadCommands;
  final int hostWriteCommands;
  final int controllerBusyMinutes;
  final int powerCycles;
  final int powerOnHours;
  final int unsafeShutdowns;
  final int mediaErrors;
  final int errorLogEntries;
  final int warningTempMinutes;
  final int criticalTempMinutes;

  /// Temperature sensors 1-8; 0 means not implemented.
  final List<int> sensorsKelvin;
}
