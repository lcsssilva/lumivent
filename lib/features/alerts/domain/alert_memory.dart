/// What the session has seen, so "stopped" and "lost" mean "was working
/// before". Only the evaluator mutates it.
class AlertMemory {
  bool pumpTurned = false;
  final fanGroupsTurned = <int>{};
  final devicesConnected = <String>{};

  /// The fan hub took a command: from then on, silence means it was lost.
  bool fanHubAnswered = false;

  void clear() {
    pumpTurned = false;
    fanGroupsTurned.clear();
    devicesConnected.clear();
    fanHubAnswered = false;
  }
}
