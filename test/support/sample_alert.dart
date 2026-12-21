import 'package:lumivent/features/alerts/domain/alert.dart';
import 'package:lumivent/features/alerts/domain/alert_area.dart';
import 'package:lumivent/features/alerts/domain/alert_key.dart';
import 'package:lumivent/features/alerts/domain/alert_kind.dart';

/// An active alert of [kind] for presentation tests.
Alert sampleAlert(AlertKind kind, {String? subject, String? subjectName}) =>
    Alert(
      key: AlertKey(kind, subject),
      severity: kind.severity,
      area: AlertArea.cpu,
      since: DateTime(2026, 1, 1, 12),
      subjectName: subjectName,
    );
