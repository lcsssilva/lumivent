import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/engine/engine_provider.dart';
import '../../../core/engine/engine_state.dart';
import '../../../core/engine/engine_state_notifier.dart';
import 'messages/fans_status.dart';

/// Last fan loop cycle in the engine (`null` until the first cycle).
class FansStatusNotifier extends Notifier<FansStatus?> {
  @override
  FansStatus? build() {
    // A dead engine's last report is not the current state.
    if (ref.watch(engineStateProvider) == EngineState.lost) return null;
    final engine = ref.watch(engineProvider);
    final sub = engine.events.listen((e) {
      if (e is FansStatus) state = e;
    });
    ref.onDispose(sub.cancel);
    return engine.lastEvent<FansStatus>();
  }
}

final fansStatusProvider = NotifierProvider<FansStatusNotifier, FansStatus?>(
  FansStatusNotifier.new,
);
