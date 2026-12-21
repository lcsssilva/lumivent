import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/strings_provider.dart';
import '../../devices/devices.dart' show devicesProvider;
import '../../fans/fans.dart' show fansStatusProvider;
import '../../monitoring/monitoring.dart'
    show monitoringProvider, sensorsStaleProvider;
import '../../preferences/preferences.dart' show preferencesProvider;
import '../domain/alert.dart';
import '../domain/alert_evaluator.dart';
import '../domain/alert_record.dart';
import '../domain/alerts_config.dart';
import '../domain/alerts_repository.dart';
import '../domain/desktop_notifier.dart';
import 'alert_inputs_reader.dart';
import 'alert_messages.dart';
import 'alerts_state.dart';

final alertsRepositoryProvider = Provider<AlertsRepository>(
  (ref) => throw UnimplementedError('alertsRepositoryProvider'),
);

final desktopNotifierProvider = Provider<DesktopNotifier>(
  (ref) => throw UnimplementedError('desktopNotifierProvider'),
);

/// Whether the data comes from the simulated backend (the composition root
/// overrides it); notifications then say so.
final alertsSimulatedProvider = Provider<bool>((ref) => false);

/// Current time of the evaluation. Overridden in tests.
final alertsClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Evaluates the alert rules against the live telemetry, keeps the active
/// alerts and the history of this session, and shows a desktop notification
/// when an alert fires.
///
/// It only observes: it never sends an engine command and never touches fans
/// or lighting. It re-evaluates whenever a source it reads changes, and arms a
/// single timer for the next moment time alone changes the outcome (a hold
/// ends), so no timer runs while nothing is pending. The composition root
/// listens to it, so it keeps running while the window is hidden.
class AlertsNotifier extends Notifier<AlertsState> {
  /// Entries kept in the session history.
  static const historyCapacity = 100;

  final _evaluator = AlertEvaluator();
  Timer? _wake;
  DesktopNotifier? _notifier;

  @override
  AlertsState build() {
    ref.onDispose(() {
      _wake?.cancel();
      final notifier = _notifier;
      if (notifier != null) unawaited(notifier.close());
    });
    void onSource(Object? previous, Object? next) => _evaluate();
    ref.listen<Object?>(monitoringProvider, onSource);
    ref.listen<Object?>(fansStatusProvider, onSource);
    ref.listen<Object?>(devicesProvider, onSource);
    ref.listen<Object?>(sensorsStaleProvider, onSource);
    return AlertsState(config: ref.read(alertsRepositoryProvider).load());
  }

  /// Reloads the saved settings (after an import).
  void reload() => _setConfig(ref.read(alertsRepositoryProvider).load());

  /// Applies a change to the settings and saves it.
  void change(AlertsConfig Function(AlertsConfig) f) {
    final next = f(state.config);
    if (next == state.config) return;
    _setConfig(next);
    ref
        .read(alertsRepositoryProvider)
        .save(next)
        // The store names the section and notifies the user; the cause and
        // stack trace are logged for troubleshooting.
        .catchError((Object e, StackTrace s) => debugPrint('$e\n$s'));
  }

  void _setConfig(AlertsConfig config) {
    state = state.copyWith(config: config);
    _evaluate();
  }

  void _evaluate() {
    final config = state.config;
    final now = ref.read(alertsClockProvider)();
    if (!config.enabled) {
      _turnOff(now);
      return;
    }
    final changes = _evaluator.evaluate(readAlertInputs(ref, now), config);

    final records = [
      for (final alert in changes.resolved)
        AlertRecord(alert: alert, resolvedAt: now),
    ];
    final next = state.copyWith(
      active: changes.active,
      history: records.isEmpty
          ? state.history
          : [
              ...records.reversed,
              ...state.history,
            ].take(historyCapacity).toList(growable: false),
    );
    if (next != state) state = next;

    if (config.notifications) changes.fired.forEach(_notify);
    _arm(changes.nextDeadline, now);
  }

  /// The master switch is off: nothing is judged, active alerts end now.
  void _turnOff(DateTime now) {
    _evaluator.reset();
    _wake?.cancel();
    if (state.active.isEmpty) return;
    state = state.copyWith(
      active: const [],
      history: [
        for (final alert in state.active.reversed)
          AlertRecord(alert: alert, resolvedAt: now),
        ...state.history,
      ].take(historyCapacity).toList(growable: false),
    );
  }

  void _arm(DateTime? deadline, DateTime now) {
    _wake?.cancel();
    _wake = null;
    if (deadline == null) return;
    // +1 ms so the hold is over when the timer fires.
    _wake = Timer(
      deadline.difference(now) + const Duration(milliseconds: 1),
      _evaluate,
    );
  }

  void _notify(Alert alert) {
    final notification = alertNotification(
      alert,
      ref.read(stringsProvider),
      ref.read(preferencesProvider).temperatureUnit,
      simulated: ref.read(alertsSimulatedProvider),
    );
    final existing = _notifier;
    final DesktopNotifier notifier;
    if (existing != null) {
      notifier = existing;
    } else {
      notifier = ref.read(desktopNotifierProvider);
      _notifier = notifier;
    }
    // The port never throws; a misbehaving implementation must not stop the
    // evaluation either.
    unawaited(
      Future<void>.sync(() => notifier.notify(notification))
          .catchError((Object e, StackTrace s) => debugPrint('$e\n$s')),
    );
  }
}

final alertsProvider = NotifierProvider<AlertsNotifier, AlertsState>(
  AlertsNotifier.new,
);
