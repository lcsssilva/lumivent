/// What the session has seen, so "stopped" and "lost" mean "was working
/// before". Only the evaluator mutates it.
class AlertMemory {
  bool pumpTurned = false;
  final fanGroupsTurned = <int>{};
  final devicesConnected = <String>{};

  void clear() {
    pumpTurned = false;
    fanGroupsTurned.clear();
    devicesConnected.clear();
  }
}
