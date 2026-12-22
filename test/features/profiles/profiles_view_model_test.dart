import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/fans/fans.dart';
import 'package:lumivent/features/lighting/lighting.dart';
import 'package:lumivent/features/profiles/presentation/view_models/profiles_ui_state.dart';
import 'package:lumivent/features/profiles/presentation/view_models/profiles_view_model.dart';
import 'package:lumivent/features/profiles/profiles.dart';

import 'profiles_rig.dart';

void main() {
  late ProfilesRig rig;
  ProfilesViewModel viewModel() =>
      rig.container.read(profilesViewModelProvider.notifier);
  ProfilesUiState ui() => rig.container.read(profilesViewModelProvider);

  setUp(() {
    rig = profilesRig();
    // The view model lives as long as the view: keep it alive.
    rig.container.listen(profilesViewModelProvider, (_, _) {});
  });

  test('starts empty', () {
    expect(ui().isEmpty, isTrue);
    expect(ui().full, isFalse);
  });

  test('saving lists the profile as matching', () {
    expect(viewModel().saveCurrent('Night'), isNull);
    expect(ui().profiles.map((p) => p.name), ['Night']);
    expect(ui().matches(ui().profiles.single), isTrue);
  });

  test('an edit afterwards shows no profile as matching', () {
    viewModel().saveCurrent('Night');
    rig.container
        .read(lightingProvider.notifier)
        .update((c) => c.copyWith(brightness: .3));
    expect(ui().matching, isEmpty);

    viewModel().apply(ui().profiles.single.id);
    expect(ui().matching, hasLength(1));
  });

  test('two profiles with the same behavior both match', () {
    viewModel().saveCurrent('A');
    viewModel().saveCurrent('B');
    expect(ui().matching, hasLength(2));
  });

  test('checkName ignores the profile being renamed', () {
    viewModel().saveCurrent('Night');
    viewModel().saveCurrent('Day');
    final night = ui().profiles.firstWhere((p) => p.name == 'Night');
    expect(viewModel().checkName('night'), ProfileIssue.duplicate);
    expect(viewModel().checkName('NIGHT', renaming: night.id), isNull);
    expect(
      viewModel().checkName('day', renaming: night.id),
      ProfileIssue.duplicate,
    );
    expect(viewModel().checkName(''), ProfileIssue.empty);
  });

  test('becomes full at the limit', () {
    for (var i = 0; i < maxProfiles; i++) {
      viewModel().saveCurrent('P$i');
    }
    expect(ui().full, isTrue);
    expect(viewModel().saveCurrent('More'), ProfileIssue.limitReached);
  });

  test('rename, update, and delete go through the application notifier', () {
    viewModel().saveCurrent('Night');
    final id = ui().profiles.single.id;
    expect(viewModel().rename(id, 'Late'), isNull);
    rig.container
        .read(fansProvider.notifier)
        .updateGroup(
          rig.container.read(fansProvider)[1].copyWith(fixedPercent: 33.0),
        );
    viewModel().updateFromCurrent(id);
    expect(ui().profiles.single.name, 'Late');
    expect(ui().profiles.single.fans[1].fixedPercent, 33);
    viewModel().delete(id);
    expect(ui().isEmpty, isTrue);
  });
}
