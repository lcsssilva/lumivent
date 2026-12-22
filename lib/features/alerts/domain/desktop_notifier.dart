import 'desktop_notification.dart';

/// Port that shows a notification on the desktop.
///
/// [notify] never throws and never blocks the caller for long: a desktop
/// without a notification service is a normal state, reported by the
/// implementation (once) and retried on the next notification.
abstract interface class DesktopNotifier {
  Future<void> notify(DesktopNotification notification);

  /// Releases the connection to the desktop.
  Future<void> close();
}
