import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/lighting/infrastructure/effect_import/file_effect_library.dart';

void main() {
  test('the location is the folder the library was given', () {
    final library = FileEffectLibrary(Directory('/sim/effects'));
    expect(library.location, '/sim/effects');
  });

  test('the location follows XDG_DATA_HOME', () {
    final library = FileEffectLibrary(
      defaultEffectsDir({'HOME': '/home/u', 'XDG_DATA_HOME': '/data/xdg'}),
    );
    expect(library.location, '/data/xdg/lumivent/effects');
  });
}
