/// Alerts: the Alerts screen, the dashboard section, the sidebar badge, and
/// the desktop notifications. Temperatures are formatted by the caller in the
/// user's unit and arrive as text.
abstract class AlertsStrings {
  const AlertsStrings();

  // Alert titles, one per kind.
  String get cpuTemperatureTitle;
  String get gpuTemperatureTitle;
  String get ssdTemperatureTitle;
  String get pumpStoppedTitle;
  String get fanStoppedTitle;
  String get gpuFanStoppedTitle;
  String get fanFailsafeTitle;
  String get ssdHealthCautionTitle;
  String get ssdHealthBadTitle;
  String get ssdCriticalWarningTitle;
  String get deviceLostTitle;
  String get telemetryStalledTitle;

  // Alert details.
  String cpuTemperatureDetail(String value, String limit);
  String gpuTemperatureDetail(String value, String limit);
  String ssdTemperatureDetail(String name, String value, String limit);
  String get pumpStoppedDetail;
  String fanStoppedDetail(String group);
  String get gpuFanStoppedDetail;
  String fanFailsafeDetail(String group);
  String ssdHealthCautionDetail(String name);
  String ssdHealthBadDetail(String name);
  String ssdCriticalWarningDetail(String name);
  String deviceLostDetail(String name);
  String get telemetryStalledDetail;

  /// Name of a hub fan group: its port, and the name the user gave it.
  String fanGroup(int port, String? name);

  /// Prefix of a notification title while the data is simulated.
  String simulatedTitle(String title);

  // Severity.
  String get severityCritical;
  String get severityWarning;

  // Screen.
  String get activeTitle;
  String get noActive;
  String get historyTitle;
  String get historyHint;
  String get noHistory;
  String get offTitle;
  String get offNotice;
  String activeSince(String time);
  String clearedBetween(String from, String to);
  String get open;

  /// Accessibility label of the sidebar badge and the dashboard count.
  String activeCount(int count);

  // Settings.
  String get settingsTitle;
  String get enabled;
  String get enabledHint;
  String get notifications;
  String get notificationsHint;
  String get cpuLimit;
  String get gpuLimit;
  String get ssdLimit;
  String get limitHint;
  String raiseLimit(String limit);
  String lowerLimit(String limit);
  String get fanAlerts;
  String get fanAlertsHint;
  String get deviceAlerts;
  String get deviceAlertsHint;
  String get ssdHealthAlerts;
  String get ssdHealthAlertsHint;

  // Dashboard section.
  String get dashboardTitle;
  String get dashboardNone;
  String get dashboardOff;
  String dashboardMore(int count);
}
