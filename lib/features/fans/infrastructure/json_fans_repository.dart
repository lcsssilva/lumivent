import '../../../core/persistence/config_store.dart';
import '../domain/fans_config.dart';
import '../domain/fans_repository.dart';
import 'fans_codec.dart';

/// Stores fan configuration in the `fans` section of config.json. Reading is
/// tolerant: see [decodeFans].
class JsonFansRepository implements FansRepository {
  JsonFansRepository(this._store);

  static const section = 'fans';
  final ConfigStore _store;

  @override
  FansConfig load() => decodeFans(_store.section(section));

  @override
  Future<void> save(FansConfig config) =>
      _store.saveSection(section, encodeFans(config));
}
