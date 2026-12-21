import 'package:lumivent/features/alerts/infrastructure/notification_bus.dart';

/// A notification bus whose close call fails.
class ThrowingCloseBus implements NotificationBus {
  @override
  Future<List<String>> capabilities() async => const [];

  @override
  Future<int> notify({
    required String summary,
    required String body,
    required int urgency,
  }) async => 1;

  @override
  Future<void> close() async => throw StateError('closed');
}
