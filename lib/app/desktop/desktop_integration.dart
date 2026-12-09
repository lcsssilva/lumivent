// Connects the window, system tray, and engine: closing hides to the tray, the
// tray shows/hides the window, toggles ARGB, and shuts down the app cleanly.
//
// The window calls use window_manager's bridge to nativeapi (`legacy.dart`),
// which keeps the 0.5.x API. Moving to the native API needs a testable window
// abstraction first.
// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:io';
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tray_manager/tray_manager.dart' as tray;
import 'package:window_manager/legacy.dart';

import '../../core/engine/isolate_engine.dart';
import '../../core/i18n/app_strings.dart';
import '../../core/i18n/strings_provider.dart';
import '../../core/persistence/config_store.dart';
import '../../core/persistence/config_write_failure.dart';
import '../../features/lighting/lighting.dart';
import '../../features/preferences/preferences.dart';
import 'desktop_actions.dart';

const _trayIcon = 'assets/icons/tray.png';
const _trayIconOff = 'assets/icons/tray-off.png';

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
    Future<void> Function(bool preventClose)? setPreventClose,
  }) : _setPreventClose = setPreventClose ?? windowManager.setPreventClose;

  final ProviderContainer _container;

  /// Re-enables or blocks the title bar's close button. The plugin call behind
  /// it is native, so tests replace it and observe the close guard directly.
  final Future<void> Function(bool preventClose) _setPreventClose;

  // Keep references alive: native objects are released by the GC.
  tray.TrayIcon? _tray;
  tray.Menu? _menu;
  tray.MenuItem? _windowItem, _argbItem, _quitItem;
  bool _quitting = false;

  @override
  bool get trayAvailable => _tray != null;

  /// Prepares the window and system tray. With [startMinimized], the window stays
  /// hidden (the GTK runner does not show it), unless no system tray exists.
  Future<void> init({required bool startMinimized}) async {
    await windowManager.setMinimumSize(const Size(1040, 680));
    await _setPreventClose(true);
    windowManager.addListener(this);
    // The runner shows the window on the first frame, after this point, and
    // window_manager reports only the show()/hide() calls it makes itself, so
    // the startup label comes from the flag instead of a visibility read.
    _setUpTray(windowVisible: !startMinimized);
    // Rewrite the labels when the interface language changes.
    _container.listen(stringsProvider, (_, _) => _syncTrayLabels());
    _container.listen(
      lightingProvider.select((s) => s.argbOff),
      (_, off) => _syncArgb(off),
      fireImmediately: true,
    );
    if (startMinimized && !trayAvailable) await showWindow();
  }

  /// Undoes [init] without quitting, when startup fails after it: the failure
  /// screen must close normally and must not show this app's tray menu.
  Future<void> release() async {
    windowManager.removeListener(this);
    _tray?.setVisible(false);
    _tray?.dispose();
    _tray = null;
    await _setPreventClose(false);
  }

  AppStrings get _strings => _container.read(stringsProvider);

  void _setUpTray({required bool windowVisible}) {
    try {
      if (!tray.TrayManager.instance.isSupported()) return;
      final icon = tray.TrayIcon.create();
      if (icon == null) return;
      icon.setTooltip('Lumivent');
      icon.setContextMenuTrigger(tray.ContextMenuTrigger.rightClicked);
      icon.addListener((e) {
        if (e is tray.TrayIconClickedEvent) unawaited(toggleWindow());
      });

      tray.MenuItem item(
        String label,
        tray.MenuItemType type,
        void Function() onClick,
      ) {
        final it = tray.MenuItem.createWithLabelAndType(label, type)!;
        it.addListener((e) {
          if (e is tray.MenuItemClickedEvent) onClick();
        });
        return it;
      }

      final strings = _strings.shell;
      _windowItem = item(
        windowVisible ? strings.hideWindow : strings.showWindow,
        tray.MenuItemType.normal,
        () => unawaited(toggleWindow()),
      );
      _argbItem = item(strings.turnOffAllArgb, tray.MenuItemType.checkbox, () {
        final lighting = _container.read(lightingProvider.notifier);
        lighting.setArgbOff(!_container.read(lightingProvider).argbOff);
      });
      _quitItem = item(
        strings.quit,
        tray.MenuItemType.normal,
        () => unawaited(quit()),
      );
      _menu = tray.Menu.create()!
        ..addItem(_windowItem)
        ..addItem(_argbItem)
        ..addSeparator()
        ..addItem(_quitItem);
      icon.setContextMenu(_menu);
      icon.setVisible(true);
      _tray = icon;
    } on Object catch (e) {
      // Without a system tray the app keeps running, but closing it exits.
      debugPrint('system tray unavailable: $e');
      _tray = null;
    }
  }

  void _syncArgb(bool off) {
    var changed = false;
    final state = off
        ? tray.MenuItemState.checked
        : tray.MenuItemState.unchecked;
    if (_argbItem?.state != state) {
      _argbItem?.state = state;
      changed = true;
    }
    if (_argbItem?.label != _strings.shell.turnOffAllArgb) {
      _argbItem?.label = _strings.shell.turnOffAllArgb;
      changed = true;
    }
    final image = tray.ImageAsset.fromAsset(off ? _trayIconOff : _trayIcon);
    if (image != null) _tray?.icon = image;
    if (changed) _refreshTrayMenu();
  }

  /// Re-publishes the menu to the tray host after an item label or state
  /// changes. The native menu updates the item in place but announces nothing
  /// on the exported D-Bus menu, so a host that caches the layout (Plasma)
  /// keeps showing the previous labels.
  void _refreshTrayMenu() {
    final menu = _menu;
    if (_tray == null || menu == null) return;
    _tray!.setContextMenu(menu);
  }

  Future<void> _syncWindowItem() async {
    if (_tray == null) return;
    final shown = await _windowIsShown();
    final strings = _strings.shell;
    final label = shown ? strings.hideWindow : strings.showWindow;
    if (_windowItem?.label == label) return;
    _windowItem?.label = label;
    _refreshTrayMenu();
  }

  /// Reads the window state for the tray: a minimized window is not on screen.
  Future<bool> _windowIsShown() async {
    return windowIsShown(
      visible: await windowManager.isVisible(),
      minimized: await windowManager.isMinimized(),
    );
  }

  /// Re-applies the catalog after a language change (labels are native state).
  void _syncTrayLabels() {
    if (_tray == null) return;
    final strings = _strings.shell;
    _argbItem?.label = strings.turnOffAllArgb;
    _quitItem?.label = strings.quit;
    _refreshTrayMenu();
    unawaited(_syncWindowItem());
  }

  Future<void> showWindow() async {
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> toggleWindow() async {
    if (await _windowIsShown()) {
      await windowManager.hide();
    } else {
      await showWindow();
    }
  }

  @override
  Future<void> quit() async {
    if (_quitting) return;
    _quitting = true;
    windowManager.removeListener(this);
    try {
      await _container.read(engineProvider).shutdown();
    } on Object catch (error, stackTrace) {
      // The shutdown must continue: the tray icon, the prevent-close flag,
      // and the window are released below.
      debugPrint('engine shutdown failed: $error\n$stackTrace');
    }
    // A lighting change still inside its save debounce is written first, so
    // the flush below includes it.
    _container.read(lightingProvider.notifier).savePending();
    await flushPendingWrites(_container.read(configStoreProvider));
    _tray?.setVisible(false);
    _tray?.dispose();
    _tray = null;
    await _setPreventClose(false);
    await windowManager.destroy();
    // destroy() closes the window and GtkApplication exits; this is only a safeguard.
    exit(0);
  }

  // ── WindowListener ──────────────────────────────────────────────────────

  @override
  void onWindowClose() {
    if (_container.read(preferencesProvider).closeToTray && trayAvailable) {
      unawaited(windowManager.hide());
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
