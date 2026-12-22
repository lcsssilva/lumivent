/// System page: environment diagnostics, runtime checks, and autostart errors.
abstract class SystemStrings {
  const SystemStrings();

  // Diagnostics page.
  String get backendTitle;
  String get dataSource;
  String get realHardware;
  String get telemetry;
  String get telemetryWaiting;
  String get telemetryLive;
  String get telemetryStale;
  String get permissionsAndDrivers;
  String get engineChecks;
  String get copyReport;
  String get reportCopied;
  String get reportTitle;

  // Diagnostic labels.
  String get udevRules;
  String get boardSensors;
  String get memorySmbus;
  String get memoryTemperature;
  String get nvmeSmartHelper;
  String get hubRpmSync;
  String get hubArgbSync;
  String get lightingLoop;

  // Environment details.
  String udevInstalled(String file);
  String udevMissing(String file);
  String boardSensorsLoaded(String modules);
  String get boardSensorsMissing;
  String memorySmbusOk(String bus);
  String get memorySmbusMissing;
  String memoryTemperatureOk(String driver);
  String get memoryTemperatureMissing;
  String nvmeHelperOk(String path);
  String nvmeHelperNoCaps(String path);
  String get nvmeHelperMissing;

  // Runtime check details.
  String get hubRpmSyncPending;
  String get hubRpmSyncOk;
  String get hubRpmSyncWarn;
  String get hubArgbSyncPending;
  String get hubArgbSyncOk;
  String get hubArgbSyncWarn;
  String get hubUnavailable;
  String get loopFamilyFans;
  String get loopFamilyBoard;
  String get loopFamilyRam;
  String get loopFamilyGpu;
  String loopFps(String fps);
  String loopFpsMs(String fps, String ms);
  String loopValue(String family, String value);

  // Environment checks in progress or without an answer.
  String get checking;
  String get checksFailed;
  String get checkTimedOut;

  // Autostart.
  String autostartFailed(String command, String stderr);
}
