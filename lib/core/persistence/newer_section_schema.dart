/// Why a section was not written: it holds data of a newer schema, which this
/// version cannot read and therefore must not replace.
class NewerSectionSchema implements Exception {
  const NewerSectionSchema();

  @override
  String toString() => 'the saved data comes from a newer version of the app';
}
