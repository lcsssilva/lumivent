import '../../../core/persistence/config_store.dart';
import '../../../core/persistence/newer_section_schema.dart';
import '../application/profile.dart';
import '../application/profiles_repository.dart';
import 'profiles_codec.dart';

/// Stores the profiles in the `profiles` section of config.json.
class JsonProfilesRepository implements ProfilesRepository {
  JsonProfilesRepository(this._store);

  static const section = 'profiles';
  final ConfigStore _store;

  @override
  List<Profile> load() => decodeProfiles(_store.section(section));

  @override
  Future<void> save(List<Profile> profiles) {
    final current = _store.section(section);
    if (isNewerProfilesSection(current)) {
      return _store.refuseSave(section, const NewerSectionSchema());
    }
    return _store.saveSection(
      section,
      encodeProfiles(profiles, unread: unreadProfiles(current)),
    );
  }
}
