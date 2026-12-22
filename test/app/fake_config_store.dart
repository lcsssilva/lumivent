import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/core/persistence/config_write_failure.dart';

/// An in-memory store for `fakeAsync` tests, whose flush can hang like a write
/// to a stuck disk.
class FakeConfigStore extends Fake implements ConfigStore {
  FakeConfigStore({this.flushHangs = false});

  final bool flushHangs;
  int flushes = 0;

  @override
  JsonMap section(String name) => {};

  @override
  Future<void> saveSection(String name, JsonMap value) async {}

  @override
  Stream<ConfigWriteFailure> get writeFailures => const Stream.empty();

  @override
  Future<void> flush() {
    flushes++;
    return flushHangs ? Completer<void>().future : Future.value();
  }
}
