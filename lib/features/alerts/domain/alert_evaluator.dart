import 'alert.dart';
import 'alert_changes.dart';
import 'alert_condition.dart';
import 'alert_inputs.dart';
import 'alert_key.dart';
import 'alert_kind.dart';
import 'alert_memory.dart';
import 'alert_observation.dart';
import 'alert_observations.dart';
import 'alert_track.dart';
import 'alerts_config.dart';

/// Decides which alerts are active, from the inputs of one instant and what
/// earlier instants established.
///
/// Deterministic: time comes only from [AlertInputs.now]. A condition must
/// hold for [AlertKind.fireAfter] before it fires and its recovery for
/// [AlertKind.clearAfter] before it clears; a missing reading counts as
/// neither. While telemetry is stale only the stalled alert is judged, and a
/// gap between evaluations longer than [maxGap] (suspend/resume, a blocked
/// isolate) restarts every pending hold, so the gap is never counted as held
/// time.
class AlertEvaluator {
  /// Longest pause between two evaluations that still counts as continuous.
  /// The app evaluates at least every second while anything is pending.
  static const maxGap = Duration(seconds: 10);

  final _tracks = <AlertKey, AlertTrack>{};
  final _memory = AlertMemory();
  DateTime? _lastAt;

  /// Forgets everything (the master switch was turned off).
  void reset() {
    _tracks.clear();
    _memory.clear();
    _lastAt = null;
  }

  AlertChanges evaluate(AlertInputs inputs, AlertsConfig config) {
    final now = inputs.now;
    final last = _lastAt;
    _lastAt = now;
    if (last != null && (now.isBefore(last) || now.difference(last) > maxGap)) {
      for (final track in _tracks.values) {
        track.pendingSince = null;
        track.clearSince = null;
      }
    }

    final observations = observeAlerts(inputs, config, _memory);
    final fired = <Alert>[];
    final resolved = <Alert>[];

    // Conditions that are no longer judged: disabled in the settings, or the
    // subject is gone. During a stall everything else keeps its state.
    for (final key in _tracks.keys.toList()) {
      if (observations.containsKey(key)) continue;
      final keepsState =
          inputs.telemetryStale &&
          key.kind != AlertKind.telemetryStalled &&
          config.allows(key.kind);
      final track = _tracks[key]!;
      if (keepsState) {
        track.pendingSince = null;
        track.clearSince = null;
        continue;
      }
      final alert = track.active;
      if (alert != null) resolved.add(alert);
      _tracks.remove(key);
    }

    for (final observation in observations.values) {
      _step(observation, now, fired, resolved);
    }
    _tracks.removeWhere((_, t) => t.isIdle);

    final active = [
      for (final t in _tracks.values)
        if (t.active != null) t.active!,
    ]..sort(_bySeverityThenAge);
    return AlertChanges(
      active: active,
      fired: fired,
      resolved: resolved,
      nextDeadline: _nextDeadline(),
    );
  }

  void _step(
    AlertObservation o,
    DateTime now,
    List<Alert> fired,
    List<Alert> resolved,
  ) {
    final kind = o.key.kind;
    final track = _tracks.putIfAbsent(o.key, AlertTrack.new);
    final alert = track.active;
    if (alert == null) {
      if (o.condition != AlertCondition.violating) {
        track.pendingSince = null;
        return;
      }
      track.pendingSince ??= now;
      if (now.difference(track.pendingSince!) < kind.fireAfter) return;
      final fresh = Alert(
        key: o.key,
        severity: kind.severity,
        area: o.area,
        since: now,
        value: o.value,
        threshold: o.threshold,
        subjectName: o.subjectName,
      );
      track.active = fresh;
      track.pendingSince = null;
      fired.add(fresh);
      return;
    }

    // Active: keep the latest known value; only a held recovery clears.
    track.active = alert.copyWith(
      value: o.value ?? alert.value,
      subjectName: o.subjectName ?? alert.subjectName,
    );
    if (o.condition != AlertCondition.recovered) {
      track.clearSince = null;
      return;
    }
    track.clearSince ??= now;
    if (now.difference(track.clearSince!) < kind.clearAfter) return;
    resolved.add(track.active!);
    track.active = null;
    track.clearSince = null;
  }

  DateTime? _nextDeadline() {
    DateTime? next;
    void consider(DateTime at) {
      if (next == null || at.isBefore(next!)) next = at;
    }

    for (final MapEntry(:key, :value) in _tracks.entries) {
      final pending = value.pendingSince;
      if (pending != null) consider(pending.add(key.kind.fireAfter));
      final clearing = value.clearSince;
      if (clearing != null) consider(clearing.add(key.kind.clearAfter));
    }
    return next;
  }

  static int _bySeverityThenAge(Alert a, Alert b) {
    final bySeverity = a.severity.index.compareTo(b.severity.index);
    if (bySeverity != 0) return bySeverity;
    final byAge = a.since.compareTo(b.since);
    return byAge != 0 ? byAge : a.key.id.compareTo(b.key.id);
  }
}
