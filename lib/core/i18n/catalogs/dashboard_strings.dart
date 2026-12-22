/// Dashboard strings: the summary cards. Names of areas that other screens
/// already label (GPU, memory, storage, health, invalid reading, stale banner)
/// come from their own catalogs.
abstract class DashboardStrings {
  const DashboardStrings();

  // Overview strip.
  String get sensors;
  String get sensorsLive;
  String get sensorsStale;
  String get devices;
  String get devicesNone;
  String devicesAllConnected(int total);
  String devicesNeedAttention(int problems, int total);

  // Section titles.
  String get overview;
  String get cooling;
  String get lighting;

  /// Shown in a card until the first sensor sample arrives.
  String get waitingFirstReading;

  /// A value without a reading, spelled out where a dash would be unclear.
  String get noReading;

  // Cooling.
  String get pump;
  String get gpuFan;
  String get stopped;
  String get safeSpeed;
  String dutyValue(int percent);
  String get noFanGroups;

  // Lighting.
  String get effect;
  String get outputs;
  String brightnessValue(int percent);
  String outputsAvailable(int available, int total);
  String get noLightingOutputs;
  String get waitingOutputStatus;

  // Storage.
  String get hottest;
  String get health;
  String driveCount(int count);

  /// Accessibility hint of a card that opens its screen.
  String get opensDetails;
}
