import 'package:flutter/foundation.dart';

import '../../application/profile.dart';
import '../../domain/profile_name.dart';

/// What the Profiles screen shows: the saved profiles (sorted by name) and
/// which of them match the current settings.
@immutable
class ProfilesUiState {
  const ProfilesUiState({required this.profiles, required this.matching});

  final List<Profile> profiles;

  /// Ids of the profiles whose behavior equals the current one. Never stored:
  /// computed from the current fans and lighting.
  final Set<String> matching;

  bool get isEmpty => profiles.isEmpty;

  /// No room for another profile.
  bool get full => profiles.length >= maxProfiles;

  bool matches(Profile profile) => matching.contains(profile.id);

  @override
  bool operator ==(Object other) =>
      other is ProfilesUiState &&
      listEquals(other.profiles, profiles) &&
      setEquals(other.matching, matching);

  @override
  int get hashCode => Object.hash(Object.hashAll(profiles), matching.length);
}
