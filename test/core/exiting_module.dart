import 'dart:isolate';

import 'package:lumivent/core/engine/engine_command.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/core/engine/engine_module.dart';

import 'exit_engine.dart';

/// Ends the engine isolate, as a crash of the real one would.
class ExitingModule implements EngineModule {
  @override
  void start(void Function(EngineEvent) emit) {}

  @override
  bool handle(EngineCommand command) {
    if (command is! ExitEngine) return false;
    Isolate.current.kill(priority: Isolate.immediate);
    return true;
  }

  @override
  void stop() {}
}
