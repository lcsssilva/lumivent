/// Profiles: the Profiles screen, its dialogs, and the validation messages.
abstract class ProfilesStrings {
  const ProfilesStrings();

  // Screen.
  String get savedTitle;
  String get intro;
  String count(int count, int max);
  String get saveCurrent;
  String get matchesCurrent;
  String savedOn(String date);

  // Empty state.
  String get emptyTitle;
  String get emptyBody;

  // Row actions (tooltips and labels).
  String get apply;
  String get update;
  String get rename;
  String get delete;
  String applyTooltip(String name);
  String updateTooltip(String name);
  String renameTooltip(String name);
  String deleteTooltip(String name);

  // Name dialog.
  String get saveDialogTitle;
  String get renameDialogTitle;
  String get nameLabel;
  String nameCounter(int length, int max);

  // Confirmations.
  String applyTitle(String name);
  String get applyBody;
  String get applyChangesFans;
  String get applyChangesLighting;
  String get applyKeeps;
  String updateTitle(String name);
  String get updateBody;
  String deleteTitle(String name);
  String get deleteBody;

  // Feedback.
  String saved(String name);
  String applied(String name);

  /// Applied, but its installed effect is gone.
  String appliedWithDefaultEffect(String name);

  // Name validation.
  String get nameEmpty;
  String nameTooLong(int max);
  String get nameDuplicate;
  String limitReached(int max);
}
