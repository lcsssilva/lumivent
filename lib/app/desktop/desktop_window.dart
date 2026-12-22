// The window calls use window_manager's bridge to nativeapi (`legacy.dart`),
// which keeps the 0.5.x API. Moving to the native API comes later.
// ignore_for_file: deprecated_member_use
import 'dart:ui' show Size;

import 'package:window_manager/legacy.dart';

/// The native window calls of the desktop integration. They only work inside
/// a running app, so tests replace this class.
class DesktopWindow {
  Future<void> setMinimumSize(Size size) => windowManager.setMinimumSize(size);

  /// Blocks or re-enables the title bar's close button.
  Future<void> setPreventClose(bool preventClose) =>
      windowManager.setPreventClose(preventClose);

  void addListener(WindowListener listener) =>
      windowManager.addListener(listener);

  void removeListener(WindowListener listener) =>
      windowManager.removeListener(listener);

  Future<void> show() => windowManager.show();
  Future<void> focus() => windowManager.focus();
  Future<void> hide() => windowManager.hide();
  Future<void> destroy() => windowManager.destroy();
  Future<bool> isVisible() => windowManager.isVisible();
  Future<bool> isMinimized() => windowManager.isMinimized();
}
