// JSON codec for the profiles section.
//
//   { "version": 1, "profiles": [
//       { "id": "...", "name": "...", "savedAt": "<ISO 8601>",
//         "fans": <fans section>, "lighting": <lighting section> } ] }
//
// Each configuration is encoded by the codec of the feature that owns it, so a
// field added there is saved here too. Reading is tolerant by profile: one
// that is broken (not an object, no id, an invalid or repeated name, a missing
// date, fans or lighting) is not loaded and is logged while the others
// survive; profiles beyond the limit are not loaded; unknown keys are ignored.
// Entries that were not loaded are written back as they were on the next save.
// A section written by a newer schema is not read, and the repository refuses
// to save over it.

import 'package:flutter/foundation.dart';

import '../../../core/persistence/config_store.dart';
import '../../fans/fans_infrastructure.dart' show decodeFans, encodeFans;
import '../../lighting/lighting_infrastructure.dart'
    show decodeLightingConfig, encodeLightingConfig;
import '../application/profile.dart';
import '../domain/profile_name.dart';

/// Schema version written to the section.
const profilesSchemaVersion = 1;

/// Whether [json] was written by a schema this version does not know.
bool isNewerProfilesSection(JsonMap json) {
  final version = json['version'];
  return version is num && version > profilesSchemaVersion;
}

List<Profile> decodeProfiles(JsonMap json) {
  if (isNewerProfilesSection(json)) {
    debugPrint(
      'Profiles: section of a newer version (${json['version']}) ignored',
    );
    return const [];
  }
  final (profiles, unread) = _read(json);
  for (final (index, _) in unread) {
    debugPrint(
      profiles.length >= maxProfiles
          ? 'Profiles: more than $maxProfiles saved, entry $index not loaded'
          : 'Profiles: entry $index is not a valid profile, dropped',
    );
  }
  return profiles;
}

/// The entries of [json] that [decodeProfiles] does not load, as they are.
List<Object?> unreadProfiles(JsonMap json) => [
  for (final (_, entry) in _read(json).$2) entry,
];

(List<Profile>, List<(int, Object?)>) _read(JsonMap json) {
  final raw = json['profiles'];
  final profiles = <Profile>[];
  final unread = <(int, Object?)>[];
  if (raw is! List) return (profiles, unread);
  for (final (index, entry) in raw.indexed) {
    final profile = profiles.length >= maxProfiles
        ? null
        : _decodeProfile(entry, profiles);
    if (profile == null) {
      unread.add((index, entry));
    } else {
      profiles.add(profile);
    }
  }
  return (profiles, unread);
}

Profile? _decodeProfile(Object? raw, List<Profile> accepted) {
  if (raw is! Map) return null;
  final id = raw['id'];
  final name = raw['name'];
  final savedAt = raw['savedAt'];
  final fans = raw['fans'];
  final lighting = raw['lighting'];
  if (id is! String || id.isEmpty || accepted.any((p) => p.id == id)) {
    return null;
  }
  if (name is! String ||
      checkProfileName(name, [for (final p in accepted) p.name]) != null) {
    return null;
  }
  final date = savedAt is String ? DateTime.tryParse(savedAt) : null;
  if (date == null || fans is! Map || lighting is! Map) return null;
  return Profile(
    id: id,
    name: normalizeProfileName(name),
    savedAt: date,
    fans: decodeFans(Map<String, Object?>.from(fans)),
    lighting: decodeLightingConfig(Map<String, Object?>.from(lighting)),
  );
}

/// [unread] entries are written after the profiles, so a profile wins over one
/// of them with the same id or name.
JsonMap encodeProfiles(
  List<Profile> profiles, {
  List<Object?> unread = const [],
}) => {
  'version': profilesSchemaVersion,
  'profiles': [
    for (final p in profiles)
      {
        'id': p.id,
        'name': p.name,
        'savedAt': p.savedAt.toUtc().toIso8601String(),
        'fans': encodeFans(p.fans),
        'lighting': encodeLightingConfig(p.lighting),
      },
    ...unread,
  ],
};
