import 'package:lumivent/features/alerts/alerts.dart';

/// A desktop notifier whose calls always fail.
class ThrowingDesktopNotifier implements DesktopNotifier {
  int calls = 0;

  @override
  Future<void> notify(DesktopNotification notification) async {
    calls++;
    throw StateError('desktop unavailable');
  }

  @override
  Future<void> close() async {}
}
