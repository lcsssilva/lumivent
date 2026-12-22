import '../../../core/persistence/config_store.dart';
import '../domain/alerts_config.dart';
import '../domain/alerts_repository.dart';
import 'alerts_codec.dart';

/// Stores the alert settings in the `alerts` section of config.json.
class JsonAlertsRepository implements AlertsRepository {
  JsonAlertsRepository(this._store);

  static const section = 'alerts';
  final ConfigStore _store;

  @override
  AlertsConfig load() => decodeAlerts(_store.section(section));

  @override
  Future<void> save(AlertsConfig config) =>
      _store.saveSection(section, encodeAlerts(config));
}
