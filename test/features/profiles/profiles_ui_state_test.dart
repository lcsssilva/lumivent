import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/presentation/view_models/profiles_ui_state.dart';
import 'package:lumivent/features/profiles/profiles.dart';

Profile _p(String id) => Profile(
  id: id,
  name: id,
  savedAt: DateTime(2026),
  fans: FansConfig.defaults(),
  lighting: LightingConfig(),
);

void main() {
  test('matches looks the profile up by id', () {
    final a = _p('a'), b = _p('b');
    final ui = ProfilesUiState(profiles: [a, b], matching: const {'b'});
    expect(ui.matches(a), isFalse);
    expect(ui.matches(b), isTrue);
  });

  test('full is true from the limit on', () {
    ProfilesUiState with_(int n) => ProfilesUiState(
      profiles: [for (var i = 0; i < n; i++) _p('p$i')],
      matching: const {},
    );
    expect(with_(maxProfiles - 1).full, isFalse);
    expect(with_(maxProfiles).full, isTrue);
    expect(with_(0).isEmpty, isTrue);
  });

  test('equal inputs make equal states', () {
    final a = _p('a');
    expect(
      ProfilesUiState(profiles: [a], matching: const {'a'}),
      ProfilesUiState(profiles: [a], matching: {'a'}),
    );
    expect(
      ProfilesUiState(profiles: [a], matching: const {'a'}),
      isNot(ProfilesUiState(profiles: [a], matching: const {})),
    );
  });
}
