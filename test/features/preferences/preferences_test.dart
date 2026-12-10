import 'package:lumivent/features/preferences/preferences_infrastructure.dart'
    show PreferencesModule;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/preferences/domain/preferences.dart';
import 'package:lumivent/features/preferences/infrastructure/preferences_codec.dart';
import 'package:lumivent/features/preferences/infrastructure/json_preferences_repository.dart';

void main() {
  test('JSON round trip', () {
    const p = Preferences(
      closeToTray: false,
      temperatureUnit: TemperatureUnit.fahrenheit,
      effectsFps: 60,
      themeMode: AppThemeMode.light,
    );
    expect(decodePreferences(encodePreferences(p)), p);
    expect(encodePreferences(p)['themeMode'], 'light');
  });

  test('an unknown theme follows the desktop', () {
    expect(
      decodePreferences({'themeMode': 'sepia'}).themeMode,
      AppThemeMode.system,
    );
    expect(decodePreferences({}).themeMode, AppThemeMode.system);
    expect(
      decodePreferences({'themeMode': 'dark'}).themeMode,
      AppThemeMode.dark,
    );
  });

  test('missing, unknown, or wrongly typed fields use defaults', () {
    final p = decodePreferences({
      'closeToTray': 'sim',
      'temperatureUnit': 'kelvin',
      'effectsFps': 144,
      'chaveNova': 1,
    });
    expect(p, const Preferences());
  });

  test('repository uses the preferences section', () async {
    final tmp = Directory.systemTemp.createTempSync('lumivent-prefs-');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final store = await ConfigStore.open(tmp);
    final repo = JsonPreferencesRepository(store);
    expect(repo.load(), const Preferences());
    await repo.save(const Preferences(effectsFps: 15));
    expect(store.section('preferences')['effectsFps'], 15);
    expect(
      JsonPreferencesRepository(await ConfigStore.open(tmp)).load(),
      const Preferences(effectsFps: 15),
    );
  });

  test(
    'the module repository reads the saved FPS without a container',
    () async {
      final tmp = Directory.systemTemp.createTempSync('lumivent-prefs-');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final store = await ConfigStore.open(tmp);
      expect(PreferencesModule.repository(store).load().effectsFps, 30);
      await PreferencesModule.repository(store)
          .save(const Preferences(effectsFps: 15));
      expect(PreferencesModule.repository(store).load().effectsFps, 15);
    },
  );
}
