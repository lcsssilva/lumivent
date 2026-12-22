import 'profiles_strings.dart';

class ProfilesStringsEn extends ProfilesStrings {
  const ProfilesStringsEn();

  @override
  String get savedTitle => 'Saved profiles';
  @override
  String get intro =>
      'A profile keeps the fan curves and the lighting settings together. '
      'Applying one never changes your physical setup: fans per port, hub '
      'wiring, group names and sizes, and where each device sits on the '
      'canvas.';
  @override
  String count(int count, int max) => '$count of $max profiles';
  @override
  String get saveCurrent => 'Save current settings…';
  @override
  String get matchesCurrent => 'Matches current settings';
  @override
  String savedOn(String date) => 'Saved $date';
  @override
  String get emptyTitle => 'No profiles yet';
  @override
  String get emptyBody =>
      'Set the fans and the lighting the way you like, then choose “Save '
      'current settings…” to keep them as a profile you can apply later. '
      'Alerts, language, and theme are not part of a profile.';
  @override
  String get apply => 'Apply';
  @override
  String get update => 'Update with current settings';
  @override
  String get rename => 'Rename';
  @override
  String get delete => 'Delete';
  @override
  String applyTooltip(String name) => 'Apply “$name”';
  @override
  String updateTooltip(String name) =>
      'Update “$name” with the current settings';
  @override
  String renameTooltip(String name) => 'Rename “$name”';
  @override
  String deleteTooltip(String name) => 'Delete “$name”';
  @override
  String get saveDialogTitle => 'Save current settings';
  @override
  String get renameDialogTitle => 'Rename profile';
  @override
  String get nameLabel => 'Profile name';
  @override
  String nameCounter(int length, int max) => '$length / $max';
  @override
  String applyTitle(String name) => 'Apply “$name”?';
  @override
  String get applyBody => 'This will change:';
  @override
  String get applyChangesFans =>
      'Fans: curves, temperature source, and response of every group.';
  @override
  String get applyChangesLighting =>
      'Lighting: effect and its values, brightness, hardware modes, per-device '
      'mode and color, and the ARGB and sleep switches.';
  @override
  String get applyKeeps =>
      'Your physical setup stays as it is: fans per port, hub wiring, group '
      'names and sizes, and device positions on the canvas.';
  @override
  String updateTitle(String name) => 'Update “$name”?';
  @override
  String get updateBody =>
      'The profile will hold the current fan and lighting settings instead of '
      'what it holds now. The current settings do not change.';
  @override
  String deleteTitle(String name) => 'Delete “$name”?';
  @override
  String get deleteBody =>
      'The profile is removed. The current settings do not change.';
  @override
  String saved(String name) => 'Profile “$name” saved.';
  @override
  String applied(String name) => 'Profile “$name” applied.';
  @override
  String get nameEmpty => 'Enter a name.';
  @override
  String nameTooLong(int max) => 'Use at most $max characters.';
  @override
  String get nameDuplicate => 'Another profile already has this name.';
  @override
  String limitReached(int max) =>
      'The limit of $max profiles is reached. Delete one to save another.';
  @override
  String appliedWithDefaultEffect(String name) =>
      'Profile "$name" applied. Its effect is no longer installed, so the default effect is in use.';
}
