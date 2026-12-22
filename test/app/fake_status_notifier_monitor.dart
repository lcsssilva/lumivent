import 'dart:async';

import 'package:lumivent/app/desktop/status_notifier_monitor.dart';

/// A monitor whose panel is added and removed by the test.
class FakeStatusNotifierMonitor implements StatusNotifierMonitor {
  FakeStatusNotifierMonitor({this._available = true});

  final _changes = StreamController<bool>.broadcast(sync: true);
  bool _available;
  bool closed = false;

  void setAvailable(bool available) {
    _available = available;
    _changes.add(available);
  }

  @override
  bool get isAvailable => _available;

  @override
  Stream<bool> get changes => _changes.stream;

  @override
  Future<void> start() async {}

  @override
  Future<void> close() async => closed = true;
}
