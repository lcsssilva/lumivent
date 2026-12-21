import 'alert_kind.dart';

/// Identity of an alert: the condition and what it is about (a fan group, an
/// SSD, a device). The same key never has two active alerts.
class AlertKey {
  const AlertKey(this.kind, [this.subject]);

  final AlertKind kind;

  /// `null` for a condition without a subject (CPU, telemetry).
  final String? subject;

  /// Stable text form, for UI keys and logs.
  String get id => subject == null ? kind.name : '${kind.name}:$subject';

  @override
  bool operator ==(Object other) =>
      other is AlertKey && other.kind == kind && other.subject == subject;

  @override
  int get hashCode => Object.hash(kind, subject);

  @override
  String toString() => 'AlertKey($id)';
}
