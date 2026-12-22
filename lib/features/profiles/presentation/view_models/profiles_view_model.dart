import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../fans/fans.dart' show fansProvider;
import '../../../lighting/lighting.dart' show lightingProvider;
import '../../application/profiles_notifier.dart';
import '../../domain/profile_issue.dart';
import '../../domain/profile_name.dart';
import 'profiles_ui_state.dart';

/// Presentation state and actions of the Profiles screen. The profiles are
/// kept by the application notifier, which saves them and hands an applied
/// profile to the fans and lighting notifiers.
class ProfilesViewModel extends Notifier<ProfilesUiState> {
  @override
  ProfilesUiState build() {
    final profiles = ref.watch(profilesProvider);
    final fans = ref.watch(fansProvider);
    final lighting = ref.watch(lightingProvider);
    return ProfilesUiState(
      profiles: profiles,
      matching: {
        for (final p in profiles)
          if (p.matches(fans, lighting)) p.id,
      },
    );
  }

  /// What is wrong with [name] as the name of a new profile, or of profile
  /// [renaming] when given; `null` when it is valid. Used while the user types.
  ProfileIssue? checkName(String name, {String? renaming}) =>
      checkProfileName(name, [
        for (final p in state.profiles)
          if (p.id != renaming) p.name,
      ]);

  /// Saves the current settings as a new profile. Returns the refusal, if any.
  ProfileIssue? saveCurrent(String name) =>
      ref.read(profilesProvider.notifier).saveCurrent(name);

  /// Whether the latest change reached the disk.
  Future<bool> get written => ref.read(profilesProvider.notifier).written;

  ProfileIssue? rename(String id, String name) =>
      ref.read(profilesProvider.notifier).rename(id, name);

  void updateFromCurrent(String id) =>
      ref.read(profilesProvider.notifier).updateFromCurrent(id);

  void delete(String id) => ref.read(profilesProvider.notifier).delete(id);

  /// Whether the profile's effect was gone and the default one was applied.
  Future<bool> apply(String id) =>
      ref.read(profilesProvider.notifier).apply(id);
}

final profilesViewModelProvider =
    NotifierProvider.autoDispose<ProfilesViewModel, ProfilesUiState>(
      ProfilesViewModel.new,
    );
