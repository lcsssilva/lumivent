/// Shell strings: navigation, system tray, About/Licenses, and configuration
/// export/import.
abstract class ShellStrings {
  const ShellStrings();

  String get dashboard;
  String get dashboardSubtitle;
  String get hardware;
  String get hardwareSubtitle;
  String get lighting;
  String get lightingSubtitle;
  String get cooling;
  String get coolingSubtitle;
  String get explore;
  String get exploreSubtitle;
  String get profiles;
  String get profilesSubtitle;
  String get history;
  String get historySubtitle;
  String get alerts;
  String get alertsSubtitle;
  String get diagnostics;
  String get diagnosticsSubtitle;
  String get settings;
  String get settingsSubtitle;
  String get settingsTooltip;

  /// Tooltip of a destination: its [label] and the keys that open it.
  String routeShortcutTooltip(String label, String keys);

  /// Sidebar header above the compact device summary.
  String get devicesHeader;
  String get detecting;

  /// Badge shown while the simulated backend is active.
  String get simulatedData;
  String get simulatedDataHint;

  // System tray.
  String get hideWindow;
  String get showWindow;
  String get turnOffAllArgb;
  String get quit;

  // About / licenses.
  String get about;
  String get legalese;
  String get licenses;

  // Configuration export/import.
  String get configuration;
  String get exportOrImport;
  String get exportOrImportDescription;
  String get export;
  String get import;
  String get exportDialogTitle;
  String get importDialogTitle;
  String exportedTo(String path);
  String importedBackupAt(String path);
  String get importConfirmTitle;
  String get importConfirmBody;
  String get importConfirmAction;
  String failed(String error);
  String get invalidJson;
  String get notAppConfig;
  String get newerVersion;
  String get noKnownSections;
  String fileTooLarge(int megabytes);

  // Startup failure screen (shown before preferences can be read).
  String get startupFailedTitle;
  String get startupFailedHint;
  String configurationAt(String path);
  String get openConfigurationFolder;
  String openFolderFailed(String error);

  /// Persistent notice after the hardware engine died.
  String get engineStopped;

  // Fans found on another AL V2 hub port (`FanPortChange`).
  String fanPortMoved(int from, int to);
  String fanPortAdded(int port);
  String fanPortAmbiguous(int port);
}
