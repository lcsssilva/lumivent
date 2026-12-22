import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/core/persistence/config_write_failure.dart';
import 'package:lumivent/core/persistence/newer_section_schema.dart';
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

  test('a section of a newer schema is never overwritten', () async {
    final newer = {
      'version': 2,
      'profiles': [
        {'id': 'x', 'name': 'From the future'},
      ],
    };
    await store.saveSection('profiles', newer);
    final before = store.file.readAsStringSync();
    final failures = <ConfigWriteFailure>[];
    store.writeFailures.listen(failures.add);

    await expectLater(
      ProfilesModule.repository(store).save([profile('Night')]),
      throwsA(isA<ConfigWriteFailure>()),
    );

    expect(failures.single.section, 'profiles');
    expect(failures.single.cause, isA<NewerSectionSchema>());
    expect(store.section('profiles'), newer);
    expect(store.file.readAsStringSync(), before);
  });

  test('entries that could not be read survive a save', () async {
    const broken = {'id': 'broken', 'name': 'Half written'};
    await store.saveSection('profiles', {
      'version': 1,
      'profiles': [broken, 'not an object'],
    });
    final repository = ProfilesModule.repository(store);

    await repository.save([profile('Night')]);
    await repository.save([profile('Day')]);

    final saved = store.section('profiles')['profiles']! as List;
    expect(saved.skip(1), [broken, 'not an object']);
    expect(repository.load().map((p) => p.name), ['Day']);
  });

  group('entries unread at load', () {
    Map<String, Object?> entry(String id, String name) => {
      'id': id,
      'name': name,
      'savedAt': '2026-12-20T00:00:00.000Z',
      'fans': <String, Object?>{},
      'lighting': <String, Object?>{},
    };
    Future<void> write(List<Object?> entries) =>
        store.saveSection('profiles', {'version': 1, 'profiles': entries});
    Object? saved() => store.section('profiles')['profiles'];

    test('survive every later save, even once they could be read', () async {
      final duplicate = entry('a', 'Copy');
      await write([entry('a', 'Night'), duplicate]);
      final repository = ProfilesModule.repository(store);
      expect(repository.load().map((p) => p.name), ['Night']);

      // The profile is renamed, then deleted.
      await repository.save([profile('Night')]);
      await repository.save([]);

      expect(saved(), [duplicate]);
    });

    test('are those of the last load, after an import', () async {
      await write([entry('a', 'Night'), entry('a', 'Old copy')]);
      final repository = ProfilesModule.repository(store)..load();

      await write([entry('b', 'Imported')]);
      repository.load();
      await repository.save([]);

      expect(saved(), isEmpty);
    });
  });
}
