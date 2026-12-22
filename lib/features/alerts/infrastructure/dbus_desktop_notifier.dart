import 'dart:io';

import '../domain/desktop_notification.dart';
import '../domain/desktop_notifier.dart';
import '../domain/notification_urgency.dart';
import 'markup_escape.dart';
import 'notification_bus.dart';

/// [DesktopNotifier] over the freedesktop notification service.
///
/// A missing service or a failed call is logged once, then ignored: the next
/// notification tries again, and the first success re-arms the log so a later
/// failure is reported again. The body is escaped when the server renders
/// markup, because SSD and device names come from hardware.
class DBusDesktopNotifier implements DesktopNotifier {
  DBusDesktopNotifier(
    this._bus, {
    void Function(String message)? log,
    this.timeout = const Duration(seconds: 5),
  }) : _log = log ?? ((message) => stderr.writeln('Lumivent: $message'));

  final NotificationBus _bus;
  final void Function(String message) _log;

  /// Longest a notification call may block before it counts as failed.
  final Duration timeout;

  bool? _markup;
  bool _failureLogged = false;

  @override
  Future<void> notify(DesktopNotification notification) async {
    try {
      final markup = _markup ??= (await _bus.capabilities().timeout(timeout))
          .contains('body-markup');
      await _bus
          .notify(
            summary: notification.title,
            body: markup ? escapeMarkup(notification.body) : notification.body,
            urgency: switch (notification.urgency) {
              NotificationUrgency.low => 0,
              NotificationUrgency.normal => 1,
              NotificationUrgency.critical => 2,
            },
          )
          .timeout(timeout);
      _failureLogged = false;
    } on Object catch (error) {
      if (!_failureLogged) {
        _failureLogged = true;
        _log('desktop notifications unavailable: $error');
      }
    }
  }

  @override
  Future<void> close() async {
    try {
      await _bus.close();
    } on Object catch (error) {
      _log('closing the notification bus failed: $error');
    }
  }
}
