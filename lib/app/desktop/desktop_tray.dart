import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart' as tray;

import '../../core/i18n/catalogs/shell_strings.dart';

const _trayIcon = 'assets/icons/tray.png';
const _trayIconOff = 'assets/icons/tray-off.png';

/// The native tray icon and its menu. Creating it succeeds even when no panel
/// shows tray icons; `StatusNotifierMonitor` answers that question.
class DesktopTray {
  // Keep references alive: native objects are released by the GC.
  tray.TrayIcon? _icon;
  tray.Menu? _menu;
  tray.MenuItem? _windowItem, _argbItem, _quitItem;

  /// Creates the icon and menu; false when the platform cannot.
  bool create({
    required ShellStrings strings,
    required bool windowVisible,
    required VoidCallback onToggleWindow,
    required VoidCallback onToggleArgb,
    required VoidCallback onQuit,
  }) {
    try {
      if (!tray.TrayManager.instance.isSupported()) return false;
      final icon = tray.TrayIcon.create();
      if (icon == null) return false;
      icon.setTooltip('Lumivent');
      icon.setContextMenuTrigger(tray.ContextMenuTrigger.rightClicked);
      icon.addListener((e) {
        if (e is tray.TrayIconClickedEvent) onToggleWindow();
      });

      tray.MenuItem item(
        String label,
        tray.MenuItemType type,
        VoidCallback onClick,
      ) {
        final it = tray.MenuItem.createWithLabelAndType(label, type)!;
        it.addListener((e) {
          if (e is tray.MenuItemClickedEvent) onClick();
        });
        return it;
      }

      _windowItem = item(
        windowVisible ? strings.hideWindow : strings.showWindow,
        tray.MenuItemType.normal,
        onToggleWindow,
      );
      _argbItem = item(
        strings.turnOffAllArgb,
        tray.MenuItemType.checkbox,
        onToggleArgb,
      );
      _quitItem = item(strings.quit, tray.MenuItemType.normal, onQuit);
      _menu = tray.Menu.create()!
        ..addItem(_windowItem)
        ..addItem(_argbItem)
        ..addSeparator()
        ..addItem(_quitItem);
      icon.setContextMenu(_menu);
      icon.setVisible(true);
      _icon = icon;
      return true;
    } on Object catch (e) {
      // Without a system tray the app keeps running, but closing it exits.
      debugPrint('system tray unavailable: $e');
      _icon = null;
      return false;
    }
  }

  void setArgb(bool off, ShellStrings strings) {
    var changed = false;
    final state = off
        ? tray.MenuItemState.checked
        : tray.MenuItemState.unchecked;
    if (_argbItem?.state != state) {
      _argbItem?.state = state;
      changed = true;
    }
    if (_argbItem?.label != strings.turnOffAllArgb) {
      _argbItem?.label = strings.turnOffAllArgb;
      changed = true;
    }
    if (_icon == null) return;
    final image = tray.ImageAsset.fromAsset(off ? _trayIconOff : _trayIcon);
    if (image != null) _icon?.icon = image;
    if (changed) _refreshMenu();
  }

  void setWindowShown(bool shown, ShellStrings strings) {
    if (_icon == null) return;
    final label = shown ? strings.hideWindow : strings.showWindow;
    if (_windowItem?.label == label) return;
    _windowItem?.label = label;
    _refreshMenu();
  }

  /// Re-applies the catalog after a language change (labels are native state).
  void setLabels(ShellStrings strings) {
    if (_icon == null) return;
    _argbItem?.label = strings.turnOffAllArgb;
    _quitItem?.label = strings.quit;
    _refreshMenu();
  }

  void dispose() {
    _icon?.setVisible(false);
    _icon?.dispose();
    _icon = null;
  }

  /// Re-publishes the menu to the tray host after an item label or state
  /// changes. The native menu updates the item in place but announces nothing
  /// on the exported D-Bus menu, so a host that caches the layout (Plasma)
  /// keeps showing the previous labels.
  void _refreshMenu() {
    final menu = _menu;
    if (menu == null) return;
    _icon?.setContextMenu(menu);
  }
}
