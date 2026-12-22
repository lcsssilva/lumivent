// Connects the window, system tray, and engine: closing hides to the tray, the
// tray shows/hides the window, toggles ARGB, and shuts down the app cleanly.
//
// The window calls use window_manager's bridge to nativeapi (`legacy.dart`);
// see `desktop_window.dart`.
// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:io';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/legacy.dart';

import '../../core/engine/engine_provider.dart';
import '../../core/i18n/app_strings.dart';
import '../../core/i18n/strings_provider.dart';
import '../../core/persistence/config_store.dart';
import '../../core/persistence/config_write_failure.dart';
import '../../features/lighting/lighting.dart';
import '../../features/preferences/preferences.dart';
import 'desktop_actions.dart';
import 'desktop_tray.dart';
import 'desktop_window.dart';
import 'quit_signals.dart';
import 'status_notifier_monitor.dart';

/// Flushes pending configuration writes at shutdown. A write failure that
/// still was not recovered is logged with its technical details (cause and
/// stack trace) and shutdown continues either way.
@visibleForTesting
Future<void> flushPendingWrites(ConfigStore store) async {
  try {
    await store.flush();
  } on ConfigWriteFailure catch (failure) {
    debugPrint('$failure\n${failure.stackTrace}');
  }
}

/// Whether the window is on screen. GTK still reports a minimized window as
/// visible, so the tray must treat it as hidden and offer to show it.
@visibleForTesting
bool windowIsShown({required bool visible, required bool minimized}) =>
    visible && !minimized;

class DesktopIntegration with WindowListener implements DesktopActions {
  DesktopIntegration(
    this._container, {
    DesktopWindow? window,
    DesktopTray? tray,
    StatusNotifierMonitor? monitor,
    this.quitSignals,
    void Function(int code) exitProcess = exit,
  }) : _window = window ?? DesktopWindow(),
       _tray = tray ?? DesktopTray(),
       _monitor = monitor ?? StatusNotifierMonitor(),
       _exit = exitProcess;

  /// Longest a quit may take before the process exits anyway. Well under the
  /// stop timeout of a `systemd --user` unit, which ends in SIGKILL.
  static const quitTimeout = Duration(seconds: 6);

  /// Longest the engine step may take, leaving time to flush the configuration.
  /// The engine itself gives up after 3 seconds.
  static const engineStopTimeout = Duration(seconds: 4);

  /// With `--minimized`, how long to wait for the panel at login.
  static const startupTrayWait = Duration(seconds: 10);

  /// How long a tray may be gone (a panel restart) before a hidden window is
  /// shown.
  static const trayLossGrace = Duration(seconds: 5);

  final ProviderContainer _container;
  final DesktopWindow _window;
  final DesktopTray _tray;
  final StatusNotifierMonitor _monitor;
  final QuitSignals? quitSignals;
  final void Function(int code) _exit;

  bool _hasTray = false;
  Future<void>? _quitRun;
  StreamSubscription<bool>? _trayChanges;

  /// Pending decision to show a hidden window that has no tray icon.
  Timer? _reveal;

  @override
  bool get trayAvailable => _hasTray && _monitor.isAvailable;

  /// Prepares the window and system tray. With [startMinimized], the window stays
  /// hidden (the GTK runner does not show it), unless no system tray shows up
  /// within [startupTrayWait].
  Future<void> init({required bool startMinimized}) async {
    await _window.setMinimumSize(const Size(1040, 680));
    await _window.setPreventClose(true);
    _window.addListener(this);
    // The runner shows the window on the first frame, after this point, and
    // window_manager reports only the show()/hide() calls it makes itself, so
    // the startup label comes from the flag instead of a visibility read.
    _hasTray = _tray.create(
      strings: _strings.shell,
      windowVisible: !startMinimized,
      onToggleWindow: () => unawaited(toggleWindow()),
      onToggleArgb: _toggleArgb,
      onQuit: () => unawaited(quit()),
    );
    if (_hasTray) await _watchTray();
    // Rewrite the labels when the interface language changes.
    _container.listen(stringsProvider, (_, _) => _syncTrayLabels());
    _container.listen(
      lightingProvider.select((s) => s.argbOff),
      (_, off) => _tray.setArgb(off, _strings.shell),
      fireImmediately: true,
    );
    if (startMinimized && !trayAvailable) {
      if (_hasTray) {
        _revealAfter(startupTrayWait);
      } else {
        await showWindow();
      }
    }
    // Last, so that a quit never runs beside the setup above.
    quitSignals?.listen(quit);
  }

  Future<void> _watchTray() async {
    _trayChanges = _monitor.changes.listen(_onTrayChanged);
    try {
      await _monitor.start().timeout(const Duration(seconds: 2));
    } on Object catch (error) {
      // Treated as no tray; a later answer still arrives through the stream.
      debugPrint('system tray check failed: $error');
    }
  }

  void _onTrayChanged(bool available) {
    _container.invalidate(trayAvailableProvider);
    if (available) {
      _reveal?.cancel();
      _reveal = null;
    } else {
      _revealAfter(trayLossGrace);
    }
  }

  /// Shows the window after [delay] if it is still hidden and has no tray.
  void _revealAfter(Duration delay) {
    _reveal ??= Timer(delay, () => unawaited(_revealHiddenWindow()));
  }

  Future<void> _revealHiddenWindow() async {
    _reveal = null;
    try {
      // A minimized window is still reachable from the task bar.
      if (trayAvailable || await _window.isVisible()) return;
      await showWindow();
    } on Object catch (error, stackTrace) {
      debugPrint('could not show the window: $error\n$stackTrace');
    }
  }

  /// Undoes [init] without quitting, when startup fails after it: the failure
  /// screen must close normally and must not show this app's tray menu.
  /// [quitSignals] belong to the caller, which releases them last.
  Future<void> release() async {
    _window.removeListener(this);
    await _stopWatchingTray();
    _tray.dispose();
    _hasTray = false;
    await _window.setPreventClose(false);
  }

  Future<void> _stopWatchingTray() async {
    _reveal?.cancel();
    _reveal = null;
    // Delivery stops at once; the returned future completes nothing of use.
    unawaited(_trayChanges?.cancel());
    _trayChanges = null;
    await _monitor.close();
  }

  AppStrings get _strings => _container.read(stringsProvider);

  void _toggleArgb() {
    final lighting = _container.read(lightingProvider.notifier);
    lighting.setArgbOff(!_container.read(lightingProvider).argbOff);
  }

  Future<void> _syncWindowItem() async {
    if (!_hasTray) return;
    _tray.setWindowShown(await _windowIsShown(), _strings.shell);
  }

  /// Reads the window state for the tray: a minimized window is not on screen.
  Future<bool> _windowIsShown() async {
    return windowIsShown(
      visible: await _window.isVisible(),
      minimized: await _window.isMinimized(),
    );
  }

  void _syncTrayLabels() {
    _tray.setLabels(_strings.shell);
    unawaited(_syncWindowItem());
  }

  Future<void> showWindow() async {
    await _window.show();
    await _window.focus();
  }

  Future<void> toggleWindow() async {
    if (await _windowIsShown()) {
      await _window.hide();
    } else {
      await showWindow();
    }
  }

  /// Shuts down in order and exits. Repeated calls (menu, window, signals)
  /// join the first one. Signals stay watched meanwhile, so that a second one
  /// does not kill the process halfway.
  @override
  Future<void> quit() => _quitRun ??= _quit();

  Future<void> _quit() async {
    // Covers a step that never finishes. The exit code stays 0: a failure
    // code would make the autostart unit restart the app the user stopped.
    final deadline = Timer(quitTimeout, () {
      debugPrint('quit did not finish in $quitTimeout; exiting');
      _exit(0);
    });
    _window.removeListener(this);
    await _step(
      'engine shutdown',
      () =>
          _container.read(engineProvider).shutdown().timeout(engineStopTimeout),
    );
    // A lighting change still inside its save debounce is written first, so
    // the flush below includes it.
    await _step(
      'lighting save',
      () => _container.read(lightingProvider.notifier).savePending(),
    );
    await _step(
      'configuration flush',
      () => flushPendingWrites(_container.read(configStoreProvider)),
    );
    await _step('tray watcher', _stopWatchingTray);
    await _step('tray icon', () {
      _tray.dispose();
      _hasTray = false;
    });
    await _step('close guard', () => _window.setPreventClose(false));
    await _step('window', _window.destroy);
    deadline.cancel();
    // destroy() closes the window and GtkApplication exits; this is only a
    // safeguard.
    _exit(0);
  }

  /// Runs one shutdown step; a failure is logged and the next step still runs.
  Future<void> _step(String name, FutureOr<void> Function() run) async {
    try {
      await run();
    } on Object catch (error, stackTrace) {
      debugPrint('$name failed during quit: $error\n$stackTrace');
    }
  }

  // ── WindowListener ──────────────────────────────────────────────────────

  @override
  void onWindowClose() {
    if (_container.read(preferencesProvider).closeToTray && trayAvailable) {
      unawaited(_window.hide());
    } else {
      unawaited(quit());
    }
  }

  @override
  void onWindowEvent(String eventName) {
    // The tray label follows every change that can alter visibility: show and
    // hide, minimize and restore (X11 reports a minimized window; Wayland does
    // not), and a focus gained after another instance presents the window.
    if (eventName == 'show' ||
        eventName == 'hide' ||
        eventName == 'minimize' ||
        eventName == 'restore' ||
        eventName == 'focus') {
      unawaited(_syncWindowItem());
    }
  }
}
