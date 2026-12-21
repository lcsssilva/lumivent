// JSON codec for the profiles section.
//
//   { "version": 1, "profiles": [
//       { "id": "...", "name": "...", "savedAt": "<ISO 8601>",
//         "fans": <fans section>, "lighting": <lighting section> } ] }
//
// Each configuration is encoded by the codec of the feature that owns it, so a
// field added there is saved here too. Reading is tolerant by profile: one
// that is broken (not an object, no id, an invalid or repeated name, a missing
// date, fans or lighting) is dropped and logged while the others survive;
// profiles beyond the limit are dropped; unknown keys are ignored. A section
// written by a newer schema is not read, so it is never overwritten.

import 'package:flutter/foundation.dart';

import '../../../core/persistence/config_store.dart';
import '../../fans/fans_infrastructure.dart' show decodeFans, encodeFans;
import '../../lighting/lighting_infrastructure.dart'
    show decodeLightingConfig, encodeLightingConfig;
import '../application/profile.dart';
import '../domain/profile_name.dart';

/// Schema version written to the section.
const profilesSchemaVersion = 1;

List<Profile> decodeProfiles(JsonMap json) {
  final version = json['version'];
  if (version is num && version > profilesSchemaVersion) {
    debugPrint('Profiles: section of a newer version ($version) ignored');
    return const [];
  }
  final raw = json['profiles'];
  if (raw is! List) return const [];
  final profiles = <Profile>[];
  for (final (index, entry) in raw.indexed) {
    if (profiles.length >= maxProfiles) {
      debugPrint('Profiles: more than $maxProfiles saved, rest dropped');
      break;
    }
    final profile = _decodeProfile(entry, profiles);
    if (profile == null) {
      debugPrint('Profiles: entry $index is not a valid profile, dropped');
    } else {
      profiles.add(profile);
    }
  }
  return profiles;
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

JsonMap encodeProfiles(List<Profile> profiles) => {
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
  ],
};
