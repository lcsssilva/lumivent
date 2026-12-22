// The window listener type is part of window_manager's 0.5.x API.
// ignore_for_file: deprecated_member_use
import 'dart:ui' show Size;

import 'package:lumivent/app/desktop/desktop_window.dart';
import 'package:window_manager/legacy.dart';

/// Records the window calls and keeps the visibility they imply.
class FakeDesktopWindow implements DesktopWindow {
  bool visible = true;
  bool minimized = false;
  bool preventClose = false;
  int shows = 0;
  int destroys = 0;
  final listeners = <WindowListener>[];

  @override
  Future<void> setMinimumSize(Size size) async {}

  @override
  Future<void> setPreventClose(bool value) async => preventClose = value;

  @override
  void addListener(WindowListener listener) => listeners.add(listener);

  @override
  void removeListener(WindowListener listener) => listeners.remove(listener);

  @override
  Future<void> show() async {
    visible = true;
    shows++;
  }

  @override
  Future<void> focus() async {}

  @override
  Future<void> hide() async => visible = false;

  @override
  Future<void> destroy() async => destroys++;

  @override
  Future<bool> isVisible() async => visible;

  @override
  Future<bool> isMinimized() async => minimized;
}
