import 'package:flutter_riverpod/misc.dart' show Override;

import '../../core/persistence/config_store.dart';
import 'application/profiles_notifier.dart';
import 'application/profiles_repository.dart';
import 'infrastructure/json_profiles_repository.dart';

/// Module composition: connects ports to implementations.
abstract final class ProfilesModule {
  static ProfilesRepository repository(ConfigStore store) =>
      JsonProfilesRepository(store);

  static List<Override> overrides(ConfigStore store) => [
    profilesRepositoryProvider.overrideWithValue(repository(store)),
  ];
}
