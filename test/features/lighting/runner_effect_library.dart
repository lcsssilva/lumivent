import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/lighting/domain/effects/effect_library.dart';
import 'package:lumivent/features/lighting/domain/effects/installed_effect.dart';

class RunnerEffectLibrary implements EffectLibrary {
  RunnerEffectLibrary(this.effect);
  final InstalledEffect effect;

  @override
  String get location => '/effects';

  @override
  Future<List<InstalledEffect>> list() async => [effect];

  @override
  Future<InstalledEffect?> find(String id) async => effect;

  @override
  Future<String> readHtml(String id) async => '<html>effect</html>';

  @override
  Future<void> remove(String id) async {}

  @override
  Future<void> saveThumbnail(String id, Uint8List png) async {}

  @override
  Future<Uint8List?> thumbnail(String id) async => null;
}
