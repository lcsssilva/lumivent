import 'shell_strings.dart';

class ShellStringsEn extends ShellStrings {
  const ShellStringsEn();

  @override
  String get dashboard => 'Dashboard';
  @override
  String get dashboardSubtitle => 'The state of the machine at a glance';
  @override
  String get hardware => 'Hardware';
  @override
  String get hardwareSubtitle => 'Components, status, and sensors';
  @override
  String get lighting => 'Lighting';
  @override
  String get lightingSubtitle => 'Effects and colors for every ARGB device';
  @override
  String get cooling => 'Cooling';
  @override
  String get coolingSubtitle =>
      'Fan curves, pump and GPU fan readings, and hub status';
  @override
  String get explore => 'Explore';
  @override
  String get exploreSubtitle => 'Effect library';
  @override
  String get profiles => 'Profiles';
  @override
  String get profilesSubtitle =>
      'Saved fan and lighting settings, ready to apply';
  @override
  String get history => 'History';
  @override
  String get historySubtitle =>
      'Minimum, average, and maximum of each sensor in the selected period';
  @override
  String get alerts => 'Alerts';
  @override
  String get alertsSubtitle => 'Active alerts, session history, and limits';
  @override
  String get diagnostics => 'Diagnostics';
  @override
  String get diagnosticsSubtitle =>
      'Backend, devices, permissions, and engine checks';
  @override
  String get settings => 'Settings';
  @override
  String get settingsSubtitle => 'Startup, preferences, and configuration';
  @override
  String get settingsTooltip => 'Settings';
  @override
  String routeShortcutTooltip(String label, String keys) => '$label ($keys)';
  @override
  String get devicesHeader => 'DEVICES';
  @override
  String get detecting => 'Detecting…';
  @override
  String get simulatedData => 'Simulated data';
  @override
  String get simulatedDataHint =>
      'No hardware is being read or controlled. Restart without '
      'LUMIVENT_BACKEND=fake to use the real devices.';
  @override
  String get hideWindow => 'Hide window';
  @override
  String get showWindow => 'Show window';
  @override
  String get turnOffAllArgb => 'Turn off all ARGB';
  @override
  String get quit => 'Quit';
  @override
  String get about => 'About';
  @override
  String get legalese =>
      'MIT License · © 2026 Lucas Silva (lcsssilva)\n'
      'Independent project, not affiliated with the hardware manufacturers.';
  @override
  String get licenses => 'Licenses…';
  @override
  String get configuration => 'Configuration';
  @override
  String get exportOrImport => 'Export or import';
  @override
  String get exportOrImportDescription =>
      'Preferences, lighting, fans, alerts, and profiles in one JSON file. '
      'Importing '
      'applies immediately and keeps a copy of the current configuration.';
  @override
  String get export => 'Export…';
  @override
  String get import => 'Import…';
  @override
  String get exportDialogTitle => 'Export configuration';
  @override
  String get importDialogTitle => 'Import configuration';
  @override
  String exportedTo(String path) => 'Configuration exported to $path.';
  @override
  String importedBackupAt(String path) =>
      'Configuration imported and applied. The previous one was saved as $path.';
  @override
  String get importConfirmTitle => 'Import configuration?';
  @override
  String get importConfirmBody =>
      'The preferences, lighting, fans, alerts, and profiles in the file '
      'replace the current ones and apply at once. A backup of the current '
      'configuration is saved first.';
  @override
  String get importConfirmAction => 'Replace';
  @override
  String failed(String error) => 'Failed. Technical details: $error';
  @override
  String get invalidJson => 'The file is not valid JSON.';
  @override
  String get notAppConfig => 'The file is not an app configuration.';
  @override
  String get newerVersion => 'The file came from a newer version of the app.';
  @override
  String get noKnownSections =>
      'The file has no preferences, lighting, fans, alerts, or profiles.';
  @override
  String fileTooLarge(int megabytes) =>
      'The file is larger than $megabytes MB and is not a configuration.';
  @override
  String get startupFailedTitle => 'Lumivent could not start';
  @override
  String get startupFailedHint =>
      'The error was written to the terminal. Check the configuration or open '
      'its folder to fix the problem.';
  @override
  String configurationAt(String path) => 'Configuration: $path';
  @override
  String get openConfigurationFolder => 'Open configuration folder';
  @override
  String openFolderFailed(String error) =>
      'Could not open the folder. Technical details: $error';
  @override
  String get engineStopped =>
      'The hardware engine stopped. Fans and lighting are no longer being '
      'controlled: quit Lumivent and open it again.';
  @override
  String fanPortMoved(int from, int to) =>
      'The fans of hub port $from are now on port $to; their lighting and '
      'speed settings moved with them.';
  @override
  String fanPortAdded(int port) =>
      'Fans found on hub port $port. Set their count and position in '
      'Lighting.';
  @override
  String fanPortAmbiguous(int port) =>
      'Fans found on hub port $port, but more than one port went silent: '
      'check its settings in Lighting and Cooling.';
}
