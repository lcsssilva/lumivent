import 'notification_urgency.dart';

/// A desktop notification, already in the user's language.
class DesktopNotification {
  const DesktopNotification({
    required this.title,
    required this.body,
    this.urgency = NotificationUrgency.normal,
  });

  final String title;
  final String body;
  final NotificationUrgency urgency;
}
