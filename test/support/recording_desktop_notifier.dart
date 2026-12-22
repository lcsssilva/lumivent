import 'package:lumivent/features/alerts/alerts.dart';

/// Records the notifications instead of calling the desktop.
class RecordingDesktopNotifier implements DesktopNotifier {
  final notifications = <DesktopNotification>[];
  int closed = 0;

  @override
  Future<void> notify(DesktopNotification notification) async {
    notifications.add(notification);
  }

  @override
  Future<void> close() async {
    closed++;
  }
}
