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

  /// The entries the last [load] did not hand out. The user never saw them, so
  /// every save writes them back, even one that a rename or a delete has made
  /// readable since.
  List<Object?>? _unread;

  @override
  List<Profile> load() {
    final json = _store.section(section);
    _unread = unreadProfiles(json);
    return decodeProfiles(json);
  }

  @override
  Future<void> save(List<Profile> profiles) {
    final current = _store.section(section);
    if (isNewerProfilesSection(current)) {
      return _store.refuseSave(section, const NewerSectionSchema());
    }
    return _store.saveSection(
      section,
      encodeProfiles(profiles, unread: _unread ??= unreadProfiles(current)),
    );
  }
}
