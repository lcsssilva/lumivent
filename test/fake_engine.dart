import 'dart:async';

import 'package:lumivent/core/engine/engine_command.dart';
import 'package:lumivent/core/engine/engine_event.dart';
import 'package:lumivent/core/engine/engine_api.dart';

class FakeEngine implements EngineApi {
  final sent = <EngineCommand>[];
  final _events = StreamController<EngineEvent>.broadcast();
  final _last = <Type, EngineEvent>{};

  /// Whether a listener is still subscribed to the event stream (the providers
  /// cancel their subscriptions when the container is disposed).
  bool get hasListeners => _events.hasListener;

  @override
  Stream<EngineEvent> get events => _events.stream;

  @override
  T? lastEvent<T extends EngineEvent>() => _last[T] as T?;

  void emit(EngineEvent e) {
    _last[e.runtimeType] = e;
    _events.add(e);
  }

  @override
  void send(EngineCommand command) => sent.add(command);

  @override
  Future<void> shutdown() async {}
}
