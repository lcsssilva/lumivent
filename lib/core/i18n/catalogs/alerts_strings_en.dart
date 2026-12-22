import 'alerts_strings.dart';

class AlertsStringsEn extends AlertsStrings {
  const AlertsStringsEn();

  @override
  String get cpuTemperatureTitle => 'CPU temperature high';
  @override
  String get gpuTemperatureTitle => 'GPU hotspot temperature high';
  @override
  String get ssdTemperatureTitle => 'SSD temperature high';
  @override
  String get pumpStoppedTitle => 'Pump stopped';
  @override
  String get fanStoppedTitle => 'Fan group stopped';
  @override
  String get gpuFanStoppedTitle => 'GPU fan stopped while hot';
  @override
  String get fanFailsafeTitle => 'Fan group on safe speed';
  @override
  String get ssdHealthCautionTitle => 'SSD health: caution';
  @override
  String get ssdHealthBadTitle => 'SSD health: poor';
  @override
  String get ssdCriticalWarningTitle => 'SSD critical warning';
  @override
  String get deviceLostTitle => 'Device lost';
  @override
  String get telemetryStalledTitle => 'Sensor readings stalled';
  @override
  String cpuTemperatureDetail(String value, String limit) =>
      'The CPU is at $value (limit $limit).';
  @override
  String gpuTemperatureDetail(String value, String limit) =>
      'The GPU hotspot is at $value (limit $limit).';
  @override
  String ssdTemperatureDetail(String name, String value, String limit) =>
      '$name is at $value (limit $limit).';
  @override
  String get pumpStoppedDetail =>
      'The AIO pump reads 0 RPM after it was turning.';
  @override
  String fanStoppedDetail(String group) =>
      '$group reads 0 RPM while the fan loop is driving it.';
  @override
  String get gpuFanStoppedDetail =>
      'The GPU fan reads 0 RPM while the hotspot is hot.';
  @override
  String fanFailsafeDetail(String group) =>
      '$group runs on the safe speed because its temperature source was lost.';
  @override
  String ssdHealthCautionDetail(String name) =>
      '$name has 10 % or less of its life left.';
  @override
  String ssdHealthBadDetail(String name) => '$name has no life left.';
  @override
  String ssdCriticalWarningDetail(String name) =>
      '$name reports an NVMe critical warning.';
  @override
  String deviceLostDetail(String name) =>
      '$name was connected and is no longer responding.';
  @override
  String get telemetryStalledDetail =>
      'Readings stopped updating. Other alerts are paused until they resume.';
  @override
  String fanGroup(int port, String? name) =>
      name == null || name.isEmpty ? 'Fan group $port' : '$name (port $port)';
  @override
  String simulatedTitle(String title) => 'Simulated data: $title';
  @override
  String get severityCritical => 'Critical';
  @override
  String get severityWarning => 'Warning';
  @override
  String get activeTitle => 'Active alerts';
  @override
  String get noActive => 'No active alerts.';
  @override
  String get historyTitle => 'This session';
  @override
  String get historyHint =>
      'Alerts that cleared since the app started. The history is not saved.';
  @override
  String get noHistory => 'No alerts have cleared since the app started.';
  @override
  String get offTitle => 'Alerts are off';
  @override
  String get offNotice =>
      'Nothing is being watched and no notification is sent. Turn alerts on in the settings below.';
  @override
  String activeSince(String time) => 'Since $time';
  @override
  String clearedBetween(String from, String to) => '$from to $to';
  @override
  String get open => 'Open';
  @override
  String activeCount(int count) =>
      count == 1 ? '1 active alert' : '$count active alerts';
  @override
  String get settingsTitle => 'Alert settings';
  @override
  String get enabled => 'Alerts';
  @override
  String get enabledHint => 'Watch temperatures, fans, devices, and SSDs.';
  @override
  String get notifications => 'Desktop notifications';
  @override
  String get notificationsHint =>
      'Show one notification when an alert starts, even with the window hidden.';
  @override
  String get cpuLimit => 'CPU temperature limit';
  @override
  String get gpuLimit => 'GPU hotspot limit';
  @override
  String get ssdLimit => 'SSD temperature limit';
  @override
  String get limitHint =>
      'Alert when the reading stays at or above the limit for 30 seconds.';
  @override
  String raiseLimit(String limit) => 'Raise: $limit';
  @override
  String lowerLimit(String limit) => 'Lower: $limit';
  @override
  String get fanAlerts => 'Fan and pump alerts';
  @override
  String get fanAlertsHint =>
      'Pump or fan stopped, GPU fan stopped while hot, safe speed.';
  @override
  String get deviceAlerts => 'Device alerts';
  @override
  String get deviceAlertsHint =>
      'A connected device is lost, or sensor readings stall.';
  @override
  String get ssdHealthAlerts => 'SSD health alerts';
  @override
  String get ssdHealthAlertsHint =>
      'Health caution or poor, and NVMe critical warnings.';
  @override
  String get dashboardTitle => 'Alerts';
  @override
  String get dashboardNone => 'No active alerts';
  @override
  String get dashboardOff => 'Alerts are off';
  @override
  String dashboardMore(int count) => '+$count more';
}
