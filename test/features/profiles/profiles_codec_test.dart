import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/infrastructure/profiles_codec.dart';
import 'package:lumivent/features/profiles/profiles.dart';

Profile _profile(String id, String name) => Profile(
  id: id,
  name: name,
  savedAt: DateTime.utc(2026, 12, 20, 10, 30),
  fans: FansConfig.defaults().replaced(
    FansConfig.defaults()[1].copyWith(
      preset: FanPreset.fixed,
      fixedPercent: 64,
      name: 'Top',
    ),
  ),
  lighting: LightingConfig(brightness: .5, effectId: 'rainbow'),
);

/// The encoded form as it comes back from disk.
JsonMap _viaJson(JsonMap map) =>
    jsonDecode(jsonEncode(map)) as Map<String, Object?>;

void main() {
  late List<String> logged;
  setUp(() {
    logged = [];
    final previous = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) logged.add(message);
    };
    addTearDown(() => debugPrint = previous);
  });

  test('round trips every profile', () {
    final saved = [_profile('a', 'Night'), _profile('b', 'Gaming')];

    final loaded = decodeProfiles(_viaJson(encodeProfiles(saved)));

    expect(loaded.map((p) => (p.id, p.name)), [
      ('a', 'Night'),
      ('b', 'Gaming'),
    ]);
    expect(loaded.first.savedAt, saved.first.savedAt);
    expect(loaded.first.fans.hasBehaviorOf(saved.first.fans), isTrue);
    expect(loaded.first.fans[1].name, 'Top');
    expect(loaded.first.lighting, saved.first.lighting);
    expect(logged, isEmpty);
  });

  test('a missing or malformed section is empty', () {
    expect(decodeProfiles({}), isEmpty);
    expect(decodeProfiles({'profiles': 'x'}), isEmpty);
  });

  test('a broken profile is dropped and logged, the others survive', () {
    final good = encodeProfiles([_profile('a', 'Night')])['profiles']! as List;
    final entry = good.single as Map<String, Object?>;
    JsonMap without(String key) => {...entry}..remove(key);

    final loaded = decodeProfiles(
      _viaJson({
        'profiles': [
          'not an object',
          without('id'),
          without('name'),
          without('savedAt'),
          without('fans'),
          without('lighting'),
          {...entry, 'savedAt': 'yesterday'},
          {...entry, 'name': '   '},
          {...entry, 'name': 'x' * (maxProfileNameLength + 1), 'id': 'z'},
          entry,
        ],
      }),
    );

    expect(loaded.map((p) => p.id), ['a']);
    expect(logged.where((l) => l.contains('dropped')), hasLength(9));
  });

  test('repeated ids and names keep the first profile', () {
    final a =
        (encodeProfiles([_profile('a', 'Night')])['profiles']! as List).single
            as Map<String, Object?>;
    final loaded = decodeProfiles(
      _viaJson({
        'profiles': [
          a,
          {...a, 'name': 'Other'},
          {...a, 'id': 'b', 'name': 'NIGHT'},
          {...a, 'id': 'c', 'name': 'Day'},
        ],
      }),
    );
    expect(loaded.map((p) => p.id), ['a', 'c']);
  });

  test('unknown fields are ignored', () {
    final saved = encodeProfiles([_profile('a', 'Night')]);
    final entry = (saved['profiles']! as List).single as Map<String, Object?>;
    final loaded = decodeProfiles(
      _viaJson({
        'future': 1,
        'profiles': [
          {...entry, 'color': 'red'},
        ],
      }),
    );
    expect(loaded, hasLength(1));
  });

  test('more than the limit keeps the first ones', () {
    final many = [
      for (var i = 0; i < maxProfiles + 3; i++) _profile('id$i', 'Profile $i'),
    ];
    final loaded = decodeProfiles(_viaJson(encodeProfiles(many)));
    expect(loaded, hasLength(maxProfiles));
    expect(loaded.last.id, 'id${maxProfiles - 1}');
    expect(logged.where((l) => l.contains('not loaded')), hasLength(3));
  });

  test('a section of a newer version is not read', () {
    final saved = encodeProfiles([_profile('a', 'Night')]);
    expect(decodeProfiles(_viaJson({...saved, 'version': 2})), isEmpty);
    expect(logged.single, contains('newer version'));
  });

  test('the encoded section carries its version', () {
    expect(encodeProfiles(const [])['version'], profilesSchemaVersion);
  });
}
