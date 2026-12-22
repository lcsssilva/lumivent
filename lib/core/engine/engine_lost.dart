import 'engine_event.dart';

/// The engine stopped without being asked to: nothing reads or controls the
/// hardware any more, and no other event follows. Emitted on the UI side.
class EngineLost extends EngineEvent {
  const EngineLost();
}
