/// Thin layer over the session D-Bus `org.freedesktop.Notifications` service
/// (swapped for a fake in tests).
abstract interface class NotificationBus {
  /// Capabilities the notification server announces (`body-markup`, …).
  Future<List<String>> capabilities();

  /// Sends one notification; returns the server's notification id.
  Future<int> notify({
    required String summary,
    required String body,
    required int urgency,
  });

  Future<void> close();
}
