import 'package:lumivent/features/lighting/domain/effects/installed_effect.dart';

import 'fake_effect_library.dart';

/// Listing and removing fail while the matching flag is set.
class FailingEffectLibrary extends FakeEffectLibrary {
  FailingEffectLibrary(
    super.effects, {
    this.failList = false,
    this.failRemove = false,
  });

  bool failList;
  bool failRemove;

  @override
  Future<List<InstalledEffect>> list() async {
    if (failList) throw StateError('unreadable folder');
    return super.list();
  }

  @override
  Future<void> remove(String id) async {
    if (failRemove) throw StateError('locked');
    return super.remove(id);
  }
}
