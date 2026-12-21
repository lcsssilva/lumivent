// Profile name rules (pure Dart): the limits and the check shared by the
// notifier, the decoder, and the dialogs.

import 'profile_issue.dart';

/// Profiles kept at most.
const maxProfiles = 20;

/// Longest name, in characters, after trimming.
const maxProfileNameLength = 40;

/// The name as stored: surrounding whitespace removed.
String normalizeProfileName(String raw) => raw.trim();

/// What is wrong with [raw] as a profile name, or `null` when it is valid.
/// [others] are the names of the other profiles; names are unique ignoring
/// case.
ProfileIssue? checkProfileName(String raw, Iterable<String> others) {
  final name = normalizeProfileName(raw);
  if (name.isEmpty) return ProfileIssue.empty;
  if (name.length > maxProfileNameLength) return ProfileIssue.tooLong;
  final key = name.toLowerCase();
  if (others.any((o) => normalizeProfileName(o).toLowerCase() == key)) {
    return ProfileIssue.duplicate;
  }
  return null;
}
