import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/profiles/profiles.dart';

void main() {
  test('a valid name has no issue and is trimmed by normalize', () {
    expect(checkProfileName('  Night  ', const []), isNull);
  });

  test('empty and blank names are refused', () {
    expect(checkProfileName('', const []), ProfileIssue.empty);
    expect(checkProfileName('   ', const []), ProfileIssue.empty);
  });

  test('the length limit counts the trimmed name', () {
    final longest = 'a' * maxProfileNameLength;
    expect(checkProfileName(' $longest ', const []), isNull);
    expect(checkProfileName('${longest}b', const []), ProfileIssue.tooLong);
  });

  test('names are unique ignoring case and surrounding spaces', () {
    expect(checkProfileName('gaming', ['Gaming']), ProfileIssue.duplicate);
    expect(checkProfileName(' GAMING ', ['gaming ']), ProfileIssue.duplicate);
    expect(checkProfileName('Gaming 2', ['Gaming']), isNull);
  });
}
