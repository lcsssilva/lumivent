import 'package:lumivent/features/alerts/infrastructure/notification_bus.dart';

/// Records notification calls; optionally fails or delays like a slow daemon.
class FakeNotificationBus implements NotificationBus {
  FakeNotificationBus(this.capabilitiesResult, {this.failFor});

  List<String> capabilitiesResult;
  Object? failFor;
  Duration? delay;
  final calls = <({String summary, String body, int urgency})>[];
  int capabilitiesCalls = 0;
  int closeCalls = 0;

  @override
  Future<List<String>> capabilities() async {
    capabilitiesCalls++;
    if (delay != null) await Future<void>.delayed(delay!);
    if (failFor case final error?) throw error;
    return capabilitiesResult;
  }

  @override
  Future<int> notify({
    required String summary,
    required String body,
    required int urgency,
  }) async {
    if (delay != null) await Future<void>.delayed(delay!);
    if (failFor case final error?) throw error;
    calls.add((summary: summary, body: body, urgency: urgency));
    return calls.length;
  }

  @override
  Future<void> close() async {
    closeCalls++;
  }
}
