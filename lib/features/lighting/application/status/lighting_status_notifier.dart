import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/engine/engine_provider.dart';
import '../../../../core/engine/engine_state.dart';
import '../../../../core/engine/engine_state_notifier.dart';
import '../messages/lighting_status.dart';

/// Last per-device output status from the engine (`null` until the first one).
class LightingStatusNotifier extends Notifier<LightingStatus?> {
  @override
  LightingStatus? build() {
    // A dead engine's last report is not the current state.
    if (ref.watch(engineStateProvider) == EngineState.lost) return null;
    final engine = ref.watch(engineProvider);
    final sub = engine.events.listen((e) {
      if (e is LightingStatus) state = e;
    });
    ref.onDispose(sub.cancel);
    return engine.lastEvent<LightingStatus>();
  }
}

final lightingStatusProvider =
    NotifierProvider<LightingStatusNotifier, LightingStatus?>(
      LightingStatusNotifier.new,
    );
