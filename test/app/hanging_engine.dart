import 'dart:async';

import '../fake_engine.dart';

/// An engine whose shutdown fails or never finishes.
class HangingEngine extends FakeEngine {
  HangingEngine({this.failure});

  final Object? failure;
  int shutdowns = 0;

  @override
  Future<void> shutdown() {
    shutdowns++;
    final error = failure;
    return error == null ? Completer<void>().future : Future.error(error);
  }
}
