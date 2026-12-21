/// Alerts module: real conditions read from the telemetry (temperatures,
/// stopped fans and pump, SSD health, lost devices, stalled sensors), shown in
/// the app and as desktop notifications. Public API: other modules import only
/// this file.
library;

export 'application/alert_messages.dart' show alertDetail, alertTitle;
export 'application/alerts_notifier.dart'
    show
        AlertsNotifier,
        alertsClockProvider,
        alertsProvider,
        alertsRepositoryProvider,
        alertsSimulatedProvider,
        desktopNotifierProvider;
export 'application/alerts_state.dart' show AlertsState;
export 'domain/alert.dart' show Alert;
export 'domain/alert_area.dart' show AlertArea;
export 'domain/alert_kind.dart' show AlertKind;
export 'domain/alert_record.dart' show AlertRecord;
export 'domain/alert_severity.dart' show AlertSeverity;
export 'domain/alerts_config.dart' show AlertsConfig, AlertsConfigX;
export 'domain/alerts_repository.dart' show AlertsRepository;
export 'domain/alert_threshold.dart' show AlertThreshold;
export 'domain/desktop_notification.dart' show DesktopNotification;
export 'domain/desktop_notifier.dart' show DesktopNotifier;
export 'domain/notification_urgency.dart' show NotificationUrgency;
export 'presentation/views/alerts_view.dart' show AlertsView;
