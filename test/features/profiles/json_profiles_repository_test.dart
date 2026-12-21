import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/profiles.dart';
import 'package:lumivent/features/profiles/profiles_infrastructure.dart'
    show ProfilesModule;

void main() {
  late Directory tmp;
  late ConfigStore store;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-profiles-');
    store = await ConfigStore.open(tmp);
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  Profile profile(String name) => Profile(
    id: name.toLowerCase(),
    name: name,
    savedAt: DateTime.utc(2026, 12, 20),
    fans: FansConfig.defaults(),
    lighting: LightingConfig(brightness: .3),
  );

  test('starts empty', () {
    expect(ProfilesModule.repository(store).load(), isEmpty);
  });

  test('saves into the profiles section and reads it back', () async {
    final repository = ProfilesModule.repository(store);
    await repository.save([profile('Night'), profile('Day')]);
    await store.flush();

    final onDisk = jsonDecode(store.file.readAsStringSync());
    expect((onDisk['profiles']['profiles'] as List), hasLength(2));

    final reopened = await ConfigStore.open(tmp);
    final loaded = ProfilesModule.repository(reopened).load();
    expect(loaded.map((p) => p.name), ['Night', 'Day']);
    expect(loaded.first.lighting.brightness, .3);
  });

  test('the other sections are left alone', () async {
    await store.saveSection('alerts', {'enabled': false});
    await ProfilesModule.repository(store).save([profile('Night')]);
    await store.flush();
    expect(store.section('alerts'), {'enabled': false});
  });
}
