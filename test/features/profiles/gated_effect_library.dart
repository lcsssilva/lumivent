import 'dart:async';
import 'dart:typed_data';

import 'package:lumivent/features/lighting/domain/effects/effect_library.dart';
import 'package:lumivent/features/lighting/domain/effects/installed_effect.dart';

/// A library whose look-up answers only when the test completes [answer].
class GatedEffectLibrary implements EffectLibrary {
  final answer = Completer<InstalledEffect?>();

  @override
  String get location => '/effects';

  @override
  Future<InstalledEffect?> find(String id) => answer.future;

  @override
  Future<List<InstalledEffect>> list() async => const [];

  @override
  Future<String> readHtml(String id) async => '<html></html>';

  @override
  Future<void> remove(String id) async {}

  @override
  Future<void> saveThumbnail(String id, Uint8List png) async {}

  @override
  Future<Uint8List?> thumbnail(String id) async => null;
}
