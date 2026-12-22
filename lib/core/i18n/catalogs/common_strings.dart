/// Strings shared by more than one area.
abstract class CommonStrings {
  const CommonStrings();

  String get cancel;
  String get save;
  String get remove;
  String get close;
  String get retry;
  String get details;
  String get technicalDetails;
  String get none;
  String get before;
  String get after;
  String get configWriteFailed;

  /// A change was not saved because the file holds data of a newer version.
  String get configNewerSchema;

  /// The configuration file could not be read and was moved to [path].
  String configRecovered(String path);

  /// Default name of a fan group (group 0–3).
  String groupName(int group);
}
