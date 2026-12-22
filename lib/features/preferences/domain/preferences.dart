// Preferences module domain (pure Dart): general app preferences.
//
// The model is a plain value object: reading tolerance and the JSON shape live
// in `infrastructure/preferences_codec.dart`.

import 'package:freezed_annotation/freezed_annotation.dart';

part 'preferences.freezed.dart';

enum TemperatureUnit { celsius, fahrenheit }

/// Interface language. English is the default (new installs and old configs).
enum AppLanguage { en, pt }

/// Interface theme. `system` follows the desktop; the palettes are the same
/// roles, so every page works in both.
enum AppThemeMode { system, light, dark }

@freezed
abstract class Preferences with _$Preferences {
  const factory Preferences({
    /// Closing the window only hides it; the app remains in the system tray.
    @Default(true) bool closeToTray,
    @Default(TemperatureUnit.celsius) TemperatureUnit temperatureUnit,

    /// Frames per second for the LED loop (the AL V2 is limited to ~15).
    @Default(30) int effectsFps,

    /// UI language; missing or unknown values fall back to English.
    @Default(AppLanguage.en) AppLanguage language,

    /// UI theme; missing or unknown values follow the desktop.
    @Default(AppThemeMode.system) AppThemeMode themeMode,
  }) = _Preferences;

  static const fpsOptions = [15, 30, 60];
}
