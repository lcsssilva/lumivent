import 'dart:ui' show VoidCallback;

import 'package:lumivent/app/desktop/desktop_tray.dart';
import 'package:lumivent/core/i18n/catalogs/shell_strings.dart';

/// A tray icon that can always be created, like the native one.
class FakeDesktopTray implements DesktopTray {
  VoidCallback? quit;
  bool disposed = false;

  @override
  bool create({
    required ShellStrings strings,
    required bool windowVisible,
    required VoidCallback onToggleWindow,
    required VoidCallback onToggleArgb,
    required VoidCallback onQuit,
  }) {
    quit = onQuit;
    return true;
  }

  @override
  void setArgb(bool off, ShellStrings strings) {}

  @override
  void setWindowShown(bool shown, ShellStrings strings) {}

  @override
  void setLabels(ShellStrings strings) {}

  @override
  void dispose() => disposed = true;
}
