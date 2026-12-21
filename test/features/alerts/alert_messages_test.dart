import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/i18n/app_strings.dart';
import 'package:lumivent/core/ui/lumivent_colors.dart';
import 'package:lumivent/features/alerts/application/alert_messages.dart';
import 'package:lumivent/features/alerts/domain/alert.dart';
import 'package:lumivent/features/alerts/domain/alert_area.dart';
import 'package:lumivent/features/alerts/domain/alert_key.dart';
import 'package:lumivent/features/alerts/domain/alert_kind.dart';
import 'package:lumivent/features/alerts/domain/alert_severity.dart';
import 'package:lumivent/features/alerts/domain/notification_urgency.dart';
import 'package:lumivent/features/alerts/presentation/alerts_format.dart';
import 'package:lumivent/features/alerts/presentation/alerts_labels.dart';
import 'package:lumivent/features/preferences/preferences.dart';

Alert _alert(
  AlertKind kind, {
  String? subject,
  String? subjectName,
  double? value,
  double? threshold,
}) => Alert(
  key: AlertKey(kind, subject),
  severity: kind.severity,
  area: AlertArea.cpu,
  since: DateTime(2026, 1, 1, 12),
  value: value,
  threshold: threshold,
  subjectName: subjectName,
);

void main() {
  test('clock is zero-padded 24-hour time', () {
    expect(formatClock(DateTime(2026, 1, 1, 3, 4, 5)), '03:04:05');
    expect(formatClock(DateTime(2026, 1, 1, 23, 59, 59)), '23:59:59');
  });

  test('every alert kind has a title and detail in both languages', () {
    final samples = <Alert>[
      _alert(AlertKind.cpuTemperature, value: 96, threshold: 95),
      _alert(AlertKind.gpuTemperature, value: 108, threshold: 105),
      _alert(
        AlertKind.ssdTemperature,
        subject: 'nvme0',
        subjectName: 'Drive',
        value: 80,
        threshold: 75,
      ),
      _alert(AlertKind.pumpStopped, value: 0),
      _alert(
        AlertKind.fanStopped,
        subject: '1',
        subjectName: 'Front',
        value: 0,
      ),
      _alert(AlertKind.gpuFanStopped, value: 0),
      _alert(AlertKind.fanFailsafe, subject: '2'),
      _alert(
        AlertKind.ssdHealthCaution,
        subject: 'nvme0',
        subjectName: 'Drive',
      ),
      _alert(AlertKind.ssdHealthBad, subject: 'nvme0', subjectName: 'Drive'),
      _alert(
        AlertKind.ssdCriticalWarning,
        subject: 'nvme0',
        subjectName: 'Drive',
      ),
      _alert(AlertKind.deviceLost, subject: 'gpu', subjectName: 'RX 9060 XT'),
      _alert(AlertKind.telemetryStalled),
    ];
    expect(samples.map((a) => a.key.kind).toSet(), AlertKind.values.toSet());
    for (final strings in [AppStrings.en, AppStrings.pt]) {
      for (final alert in samples) {
        expect(alertTitle(alert.key.kind, strings), isNotEmpty);
        expect(
          alertDetail(alert, strings, TemperatureUnit.celsius),
          isNotEmpty,
        );
      }
    }
  });

  test('the subject names the group, drive, or device; none for the rest', () {
    final en = AppStrings.en;
    expect(
      alertSubject(
        _alert(AlertKind.fanStopped, subject: '1', subjectName: 'Front'),
        en,
      ),
      en.alerts.fanGroup(1, 'Front'),
    );
    expect(
      alertSubject(_alert(AlertKind.fanFailsafe, subject: '2'), en),
      en.alerts.fanGroup(2, null),
    );
    for (final kind in [
      AlertKind.ssdTemperature,
      AlertKind.ssdHealthCaution,
      AlertKind.ssdHealthBad,
      AlertKind.ssdCriticalWarning,
      AlertKind.deviceLost,
    ]) {
      expect(
        alertSubject(_alert(kind, subject: 'nvme0', subjectName: 'Drive'), en),
        'Drive',
      );
      expect(alertSubject(_alert(kind, subject: 'nvme0'), en), 'nvme0');
    }
    for (final kind in [
      AlertKind.cpuTemperature,
      AlertKind.gpuTemperature,
      AlertKind.pumpStopped,
      AlertKind.gpuFanStopped,
      AlertKind.telemetryStalled,
    ]) {
      expect(alertSubject(_alert(kind), en), isNull);
    }
  });

  test('details include the subject, values, limit, and unit', () {
    final en = AppStrings.en;
    expect(
      alertDetail(
        _alert(AlertKind.cpuTemperature, value: 95, threshold: 90),
        en,
        TemperatureUnit.fahrenheit,
      ),
      'The CPU is at 203 °F (limit 194 °F).',
    );
    expect(
      alertDetail(
        _alert(
          AlertKind.ssdTemperature,
          subject: 'nvme0',
          subjectName: 'Drive',
          value: 80,
          threshold: 75,
        ),
        en,
        TemperatureUnit.celsius,
      ),
      'Drive is at 80 °C (limit 75 °C).',
    );
    expect(
      alertDetail(
        _alert(
          AlertKind.fanStopped,
          subject: '2',
          subjectName: 'Front',
          value: 0,
        ),
        en,
        TemperatureUnit.celsius,
      ),
      contains('Front (port 2)'),
    );
    expect(
      alertDetail(
        _alert(AlertKind.fanStopped, subject: '2', value: 0),
        en,
        TemperatureUnit.celsius,
      ),
      contains('Fan group 2'),
    );
    expect(
      alertDetail(
        _alert(AlertKind.deviceLost, subject: 'gpu', subjectName: 'RX 9060 XT'),
        en,
        TemperatureUnit.celsius,
      ),
      contains('RX 9060 XT'),
    );
  });

  test('a notification follows severity and marks simulated data', () {
    final critical = _alert(AlertKind.cpuTemperature, value: 96, threshold: 95);
    final notification = alertNotification(
      critical,
      AppStrings.en,
      TemperatureUnit.celsius,
    );
    expect(notification.title, 'CPU temperature high');
    expect(notification.urgency, NotificationUrgency.critical);
    expect(notification.body, 'The CPU is at 96 °C (limit 95 °C).');

    final warning = alertNotification(
      _alert(AlertKind.telemetryStalled),
      AppStrings.en,
      TemperatureUnit.celsius,
      simulated: true,
    );
    expect(warning.title, 'Simulated data: Sensor readings stalled');
    expect(warning.urgency, NotificationUrgency.normal);

    final pt = alertNotification(
      critical,
      AppStrings.pt,
      TemperatureUnit.celsius,
    );
    expect(pt.title, 'Temperatura da CPU alta');
  });

  test('severity labels, icons, and colors match the level', () {
    final colors = LumiventColors.dark;
    expect(severityLabel(AlertSeverity.critical, AppStrings.en), 'Critical');
    expect(severityLabel(AlertSeverity.warning, AppStrings.pt), 'Atenção');
    expect(severityColor(AlertSeverity.critical, colors), colors.danger);
    expect(severityColor(AlertSeverity.warning, colors), colors.warn);
    expect(
      severityIcon(AlertSeverity.critical),
      isNot(severityIcon(AlertSeverity.warning)),
    );
  });
}
