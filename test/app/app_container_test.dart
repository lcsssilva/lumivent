// Tests built on the app container must not read this user's data.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/lighting/infrastructure/effect_import/file_effect_library.dart';
import 'package:lumivent/features/lighting/lighting.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';

void main() {
  test('the effect library of the app container is temporary', () async {
    final tmp = Directory.systemTemp.createTempSync('lumivent-container-');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final container = appContainer(
      await ConfigStore.open(tmp),
      FakeEngine(),
      FakeAutostart(),
    );
    addTearDown(container.dispose);

    final library = container.read(effectLibraryProvider) as FileEffectLibrary;
    expect(library.dir.path, startsWith(tmp.path));
  });
}
