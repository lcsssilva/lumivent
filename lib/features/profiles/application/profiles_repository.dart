import 'profile.dart';

/// Persistence port for the saved profiles. It is declared in `application/`
/// beside [Profile], which the pure `domain/` layer cannot name.
abstract interface class ProfilesRepository {
  List<Profile> load();
  Future<void> save(List<Profile> profiles);
}
