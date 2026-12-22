import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'engine_lost.dart';
import 'engine_provider.dart';
import 'engine_state.dart';

/// The engine's state for the whole app. What the engine reported is current
/// only while it is [EngineState.running].
class EngineStateNotifier extends Notifier<EngineState> {
  @override
  EngineState build() {
    final engine = ref.watch(engineProvider);
    final sub = engine.events.listen((e) {
      if (e is EngineLost) state = EngineState.lost;
    });
    ref.onDispose(sub.cancel);
    return engine.lastEvent<EngineLost>() == null
        ? EngineState.running
        : EngineState.lost;
  }
}

final engineStateProvider = NotifierProvider<EngineStateNotifier, EngineState>(
  EngineStateNotifier.new,
);
