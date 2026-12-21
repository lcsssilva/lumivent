import 'package:lumivent/features/profiles/profiles.dart';

/// Keeps the profiles in memory and counts the saves.
class MemoryProfilesRepository implements ProfilesRepository {
  MemoryProfilesRepository([List<Profile> profiles = const []])
    : profiles = [...profiles];

  List<Profile> profiles;
  int saves = 0;

  @override
  List<Profile> load() => [...profiles];

  @override
  Future<void> save(List<Profile> p) async {
    profiles = [...p];
    saves++;
  }
}
