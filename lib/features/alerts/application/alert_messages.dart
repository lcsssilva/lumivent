// Text of an alert, shared by the Alerts screen and the desktop
// notifications, in the language and temperature unit of the caller.

import '../../../core/i18n/app_strings.dart';
import '../../monitoring/monitoring.dart' show formatTemp;
import '../../preferences/preferences.dart' show TemperatureUnit;
import '../domain/alert.dart';
import '../domain/alert_kind.dart';
import '../domain/desktop_notification.dart';
import '../domain/notification_urgency.dart';
import '../domain/alert_severity.dart';

/// Short title of an alert kind.
String alertTitle(AlertKind kind, AppStrings strings) {
  final s = strings.alerts;
  return switch (kind) {
    AlertKind.cpuTemperature => s.cpuTemperatureTitle,
    AlertKind.gpuTemperature => s.gpuTemperatureTitle,
    AlertKind.ssdTemperature => s.ssdTemperatureTitle,
    AlertKind.pumpStopped => s.pumpStoppedTitle,
    AlertKind.fanStopped => s.fanStoppedTitle,
    AlertKind.gpuFanStopped => s.gpuFanStoppedTitle,
    AlertKind.fanFailsafe => s.fanFailsafeTitle,
    AlertKind.ssdHealthCaution => s.ssdHealthCautionTitle,
    AlertKind.ssdHealthBad => s.ssdHealthBadTitle,
    AlertKind.ssdCriticalWarning => s.ssdCriticalWarningTitle,
    AlertKind.deviceLost => s.deviceLostTitle,
    AlertKind.telemetryStalled => s.telemetryStalledTitle,
  };
}

/// What [alert] is about (the fan group, drive, or device), or `null` for
/// kinds without a subject (CPU, GPU, pump, GPU fan, stalled telemetry).
String? alertSubject(Alert alert, AppStrings strings) {
  final subject = alert.key.subject;
  final name = alert.subjectName ?? subject ?? '';
  return switch (alert.key.kind) {
    AlertKind.fanStopped || AlertKind.fanFailsafe => strings.alerts.fanGroup(
      int.tryParse(subject ?? '') ?? 0,
      alert.subjectName,
    ),
    AlertKind.ssdTemperature ||
    AlertKind.ssdHealthCaution ||
    AlertKind.ssdHealthBad ||
    AlertKind.ssdCriticalWarning ||
    AlertKind.deviceLost => name,
    AlertKind.cpuTemperature ||
    AlertKind.gpuTemperature ||
    AlertKind.pumpStopped ||
    AlertKind.gpuFanStopped ||
    AlertKind.telemetryStalled => null,
  };
}

/// One sentence about [alert]: the subject and, for a threshold, the value
/// and the limit in [unit].
String alertDetail(Alert alert, AppStrings strings, TemperatureUnit unit) {
  final s = strings.alerts;
  final subject = alert.key.subject;
  final name = alert.subjectName ?? subject ?? '';
  final value = formatTemp(alert.value, unit);
  final limit = formatTemp(alert.threshold, unit);
  String group() => alertSubject(alert, strings) ?? '';
  return switch (alert.key.kind) {
    AlertKind.cpuTemperature => s.cpuTemperatureDetail(value, limit),
    AlertKind.gpuTemperature => s.gpuTemperatureDetail(value, limit),
    AlertKind.ssdTemperature => s.ssdTemperatureDetail(name, value, limit),
    AlertKind.pumpStopped => s.pumpStoppedDetail,
    AlertKind.fanStopped => s.fanStoppedDetail(group()),
    AlertKind.gpuFanStopped => s.gpuFanStoppedDetail,
    AlertKind.fanFailsafe => s.fanFailsafeDetail(group()),
    AlertKind.ssdHealthCaution => s.ssdHealthCautionDetail(name),
    AlertKind.ssdHealthBad => s.ssdHealthBadDetail(name),
    AlertKind.ssdCriticalWarning => s.ssdCriticalWarningDetail(name),
    AlertKind.deviceLost => s.deviceLostDetail(name),
    AlertKind.telemetryStalled => s.telemetryStalledDetail,
  };
}

/// The notification for a newly fired [alert]. [simulated] says so in the
/// title, so a screenshot or a report never mistakes it for real hardware.
DesktopNotification alertNotification(
  Alert alert,
  AppStrings strings,
  TemperatureUnit unit, {
  bool simulated = false,
}) {
  final title = alertTitle(alert.key.kind, strings);
  return DesktopNotification(
    title: simulated ? strings.alerts.simulatedTitle(title) : title,
    body: alertDetail(alert, strings, unit),
    urgency: alert.severity == AlertSeverity.critical
        ? NotificationUrgency.critical
        : NotificationUrgency.normal,
  );
}
