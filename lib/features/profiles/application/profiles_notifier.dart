import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/config_write_failure.dart';
import '../../../core/persistence/newer_section_schema.dart';
import '../../fans/fans.dart' show fansProvider;
import '../../lighting/lighting.dart'
    show
        LightingConfigX,
        defaultEffectId,
        effectLibraryProvider,
        htmlEffectSlugOf,
        lightingProvider;
import '../domain/profile_issue.dart';
import '../domain/profile_name.dart';
import 'profile.dart';
import 'profiles_repository.dart';

final profilesRepositoryProvider = Provider<ProfilesRepository>(
  (ref) => throw UnimplementedError('profilesRepositoryProvider'),
);

/// Current time of a save. Overridden in tests.
final profilesClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// The saved profiles, sorted by name (ignoring case).
///
/// A profile snapshots the current fans and lighting configuration. Applying
/// one hands its behavior to the two notifiers, which send one engine command
/// each and save like any other edit; a failed save reaches the user through
/// the store's failure notification. No profile is marked active: matching is
/// computed from the current configuration ([Profile.matches]).
class ProfilesNotifier extends Notifier<List<Profile>> {
  /// Counts applications, so that only the latest one takes effect.
  int _applications = 0;

  /// Whether the latest change to the profiles reached the disk. A failure is
  /// announced by the store; a caller only needs this before saying "saved".
  Future<bool> get written => _written;
  Future<bool> _written = Future.value(true);

  @override
  List<Profile> build() => _sorted(ref.read(profilesRepositoryProvider).load());

  /// Saves the current fans and lighting as a new profile named [name].
  /// Returns why it was refused, or `null` when it was saved.
  ProfileIssue? saveCurrent(String name) {
    if (state.length >= maxProfiles) return ProfileIssue.limitReached;
    final issue = checkProfileName(name, [for (final p in state) p.name]);
    if (issue != null) return issue;
    final now = ref.read(profilesClockProvider)();
    _set([
      ...state,
      Profile(
        id: _newId(now),
        name: normalizeProfileName(name),
        savedAt: now,
        fans: ref.read(fansProvider),
        lighting: ref.read(lightingProvider),
      ),
    ]);
    return null;
  }

  /// Renames profile [id]. Returns why it was refused, or `null`.
  ProfileIssue? rename(String id, String name) {
    final profile = _find(id);
    if (profile == null) return null;
    final issue = checkProfileName(name, [
      for (final p in state)
        if (p.id != id) p.name,
    ]);
    if (issue != null) return issue;
    _replace(profile.copyWith(name: normalizeProfileName(name)));
    return null;
  }

  /// Replaces what profile [id] holds with the current settings.
  void updateFromCurrent(String id) {
    final profile = _find(id);
    if (profile == null) return;
    _replace(
      profile.copyWith(
        savedAt: ref.read(profilesClockProvider)(),
        fans: ref.read(fansProvider),
        lighting: ref.read(lightingProvider),
      ),
    );
  }

  void delete(String id) => _set([
    for (final p in state)
      if (p.id != id) p,
  ]);

  /// Applies profile [id]: its fans and lighting behavior replace the current
  /// one, the physical setup stays. Does nothing for an unknown id.
  ///
  /// A profile whose installed effect was removed is applied with the default
  /// effect; the result says whether that happened, so the user can be told.
  Future<bool> apply(String id) async {
    var profile = _find(id);
    if (profile == null) return false;
    final application = ++_applications;
    final slug = htmlEffectSlugOf(profile.lighting.effectId);
    var missing = false;
    // Native effects need no look-up and are applied at once.
    if (slug != null) {
      missing = await _isMissing(slug);
      // The profile may have changed or gone meanwhile (a fan port move).
      profile = _find(id);
    }
    if (profile == null || application != _applications) return false;
    var lighting = profile.lighting;
    final replaced = missing && htmlEffectSlugOf(lighting.effectId) == slug;
    if (replaced) lighting = lighting.copyWith(effectId: defaultEffectId);
    ref.read(fansProvider.notifier).applyBehaviorOf(profile.fans);
    ref.read(lightingProvider.notifier).applyBehaviorOf(lighting);
    return replaced;
  }

  /// Whether effect [slug] is known not to be installed. A library that cannot
  /// be read proves nothing: the profile is then kept as saved.
  Future<bool> _isMissing(String slug) async {
    try {
      return await ref.read(effectLibraryProvider).find(slug) == null;
    } on Object catch (e, s) {
      debugPrint('effect library: $e\n$s');
      return false;
    }
  }

  /// The fans of hub port [from] moved to port [to]: every saved profile
  /// moves the settings of the two ports as well, so applying an older one
  /// does not put a curve or an effect on the wrong fans.
  void portMoved(int from, int to) {
    if (state.isEmpty || from == to) return;
    _set([
      for (final p in state)
        p.copyWith(
          fans: p.fans.withGroupsSwapped(from, to),
          lighting: p.lighting.withFanPortMoved(from, to),
        ),
    ]);
  }

  /// Reloads the saved profiles (after an import).
  void reload() => state = _sorted(ref.read(profilesRepositoryProvider).load());

  Profile? _find(String id) => state.where((p) => p.id == id).firstOrNull;

  void _replace(Profile profile) =>
      _set([for (final p in state) p.id == profile.id ? profile : p]);

  void _set(List<Profile> profiles) {
    state = _sorted(profiles);
    _written = ref
        .read(profilesRepositoryProvider)
        .save(state)
        .then(
          (_) => true,
          // The store names the section and notifies the user; the cause and
          // stack trace are logged for troubleshooting.
          onError: (Object e, StackTrace s) {
            debugPrint('$e\n$s');
            // A refused save never will be written, so the list goes back to
            // what the store holds. After other failures the store keeps the
            // change and writes it with the next successful save.
            if (e is ConfigWriteFailure && e.cause is NewerSectionSchema) {
              reload();
            }
            return false;
          },
        );
  }

  String _newId(DateTime now) {
    final base = now.microsecondsSinceEpoch.toRadixString(36);
    var id = base;
    for (var n = 2; state.any((p) => p.id == id); n++) {
      id = '$base-$n';
    }
    return id;
  }

  static List<Profile> _sorted(List<Profile> profiles) =>
      List.unmodifiable(<Profile>[...profiles]..sort(_byName));

  static int _byName(Profile a, Profile b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return byName != 0 ? byName : a.id.compareTo(b.id);
  }
}

final profilesProvider = NotifierProvider<ProfilesNotifier, List<Profile>>(
  ProfilesNotifier.new,
);
