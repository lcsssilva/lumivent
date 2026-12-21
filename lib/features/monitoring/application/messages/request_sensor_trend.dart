import '../../../../core/engine/engine_command.dart';

/// Requests the whole sensor trend (the History screen calls this when it
/// first needs it).
class RequestSensorTrend extends EngineCommand {
  const RequestSensorTrend();
}
