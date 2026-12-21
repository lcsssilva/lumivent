import 'package:flutter_riverpod/misc.dart' show Override;

import '../../core/persistence/config_store.dart';
import 'application/alerts_notifier.dart';
import 'domain/alerts_repository.dart' show AlertsRepository;
import 'domain/desktop_notifier.dart' show DesktopNotifier;
import 'infrastructure/dbus_desktop_notifier.dart';
import 'infrastructure/dbus_notification_bus.dart';
import 'infrastructure/json_alerts_repository.dart';

/// Module composition: connects ports to implementations.
abstract final class AlertsModule {
  static AlertsRepository repository(ConfigStore store) =>
      JsonAlertsRepository(store);

  static DesktopNotifier desktopNotifier() =>
      DBusDesktopNotifier(DBusNotificationBus());

  /// [simulated] marks the notifications as coming from simulated data.
  static List<Override> overrides(
    ConfigStore store, {
    DesktopNotifier? notifier,
    bool simulated = false,
  }) => [
    alertsRepositoryProvider.overrideWithValue(repository(store)),
    desktopNotifierProvider.overrideWithValue(notifier ?? desktopNotifier()),
    alertsSimulatedProvider.overrideWithValue(simulated),
  ];
}
