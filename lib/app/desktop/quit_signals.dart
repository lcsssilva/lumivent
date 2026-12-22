import 'dart:async';
import 'dart:io';

/// Turns SIGTERM and SIGINT into the app's ordered quit.
///
/// It listens from the moment it is created, early in startup. A signal that
/// arrives before [listen] is held and delivered by it; if startup does not get
/// there within [startupDeadline], or a second signal arrives first, the
/// process exits without the ordered shutdown: the engine may already be
/// running then, but there is no window or tray integration to stop it through.
class QuitSignals {
  QuitSignals({
    Iterable<Stream<ProcessSignal>>? signals,
    this.startupDeadline = const Duration(seconds: 3),
    void Function(int code) exitProcess = exit,
  }) : _exit = exitProcess {
    for (final signal
        in signals ??
            [ProcessSignal.sigterm.watch(), ProcessSignal.sigint.watch()]) {
      _subscriptions.add(signal.listen(_onSignal));
    }
  }

  final Duration startupDeadline;
  final void Function(int code) _exit;
  final _subscriptions = <StreamSubscription<ProcessSignal>>[];
  Future<void> Function()? _quit;
  Timer? _deadline;
  bool _pending = false;
  bool _held = false;

  /// Whether a signal arrived that [listen] has not received yet.
  bool get pending => _pending;

  /// Calls [quit] for each signal, including one already received. [quit] must
  /// ignore repeated calls.
  void listen(Future<void> Function() quit) {
    _quit = quit;
    if (!_pending) return;
    _pending = false;
    _deadline?.cancel();
    unawaited(quit());
  }

  /// From now on a signal is only recorded in [pending]: it neither exits nor
  /// quits, so a bounded cleanup runs to its end. Undone only by [dispose].
  void hold() {
    _held = true;
    _deadline?.cancel();
  }

  /// Restores the default behavior of the signals.
  Future<void> dispose() async {
    _deadline?.cancel();
    _quit = null;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }

  void _onSignal(ProcessSignal signal) {
    stderr.writeln('Lumivent: received $signal, quitting');
    final quit = _quit;
    if (_held) {
      _pending = true;
    } else if (quit != null) {
      unawaited(quit());
    } else if (_pending) {
      _exit(0);
    } else {
      _pending = true;
      _deadline = Timer(startupDeadline, () => _exit(0));
    }
  }
}
