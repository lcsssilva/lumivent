// The simulated backend must not touch the user's real setup: configuration,
// effect library, and autostart.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/backend/backend_mode.dart';
import 'package:lumivent/app/module_overrides.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/lighting/infrastructure/effect_import/file_effect_library.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/system/infrastructure/simulated_autostart.dart';
import 'package:lumivent/features/system/infrastructure/systemd_autostart.dart';
import 'package:lumivent/features/system/system.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('lumivent-sim-'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('the simulated backend has its own configuration directory', () {
    const home = {'HOME': '/home/u'};
    const xdg = {'HOME': '/home/u', 'XDG_CONFIG_HOME': '/x'};
    expect(
      configDirFor(BackendMode.fake, home).path,
      '/home/u/.config/lumivent-simulated',
    );
    expect(configDirFor(BackendMode.fake, xdg).path, '/x/lumivent-simulated');
    expect(configDirFor(BackendMode.isolate, xdg).path, '/x/lumivent');
  });

  Future<ProviderContainer> open(BackendMode mode) async {
    final store = await ConfigStore.open(tmp);
    final container = ProviderContainer(
      overrides: moduleOverrides(store, mode: mode, executable: '/opt/app'),
    );
    addTearDown(container.dispose);
    return container;
  }

  String effectsPath(ProviderContainer container) =>
      (container.read(effectLibraryProvider) as FileEffectLibrary).dir.path;

  test('simulated mode changes nothing on the system', () async {
    final container = await open(BackendMode.fake);

    final autostart = container.read(autostartServiceProvider);
    expect(autostart, isA<SimulatedAutostart>());
    await autostart.enable();
    expect((await autostart.status()).enabled, isTrue);
    await autostart.disable();
    expect((await autostart.status()).enabled, isFalse);
    expect(effectsPath(container), '${tmp.path}/effects');
  });

  test('the real backend keeps the user library and systemd', () async {
    final container = await open(BackendMode.isolate);

    expect(container.read(autostartServiceProvider), isA<SystemdAutostart>());
    expect(effectsPath(container), defaultEffectsDir().path);
  });
}
