// bootstrap() itself needs the window and tray plugins; these tests cover the
// platform-free cleanup it runs when startup fails after the engine spawned.
import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/bootstrap.dart';

import 'hanging_engine.dart';
import 'recording_engine.dart';

void main() {
  test(
    'a startup failure stops the engine first, then providers and desktop',
    () async {
      final order = <String>[];
      final probe = Provider<int>((ref) {
        ref.onDispose(() => order.add('providers'));
        return 0;
      });
      final container = ProviderContainer()..read(probe);

      await releaseAfterStartupFailure(
        engine: RecordingEngine(order),
        container: container,
        releaseDesktop: () async => order.add('desktop'),
      );

      expect(order, ['engine', 'providers', 'desktop']);
    },
  );

  test('the engine is shut down even when an earlier step fails', () async {
    final order = <String>[];

    await releaseAfterStartupFailure(
      engine: RecordingEngine(order),
      releaseDesktop: () async => throw StateError('window channel gone'),
    );

    expect(order, ['engine']);
  });

  test('a release that hangs keeps neither step from running', () {
    fakeAsync((async) {
      final order = <String>[];
      final engine = HangingEngine();
      var finished = false;

      unawaited(
        releaseAfterStartupFailure(
          engine: engine,
          releaseDesktop: () {
            order.add('desktop');
            return Completer<void>().future;
          },
        ).then((_) => finished = true),
      );
      async.flushMicrotasks();
      expect(engine.shutdowns, 1);
      async.elapse(const Duration(seconds: 10));

      expect(order, ['desktop']);
      expect(finished, isTrue);
    });
  });
}
