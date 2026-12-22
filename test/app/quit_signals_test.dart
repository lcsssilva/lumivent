import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/desktop/quit_signals.dart';

void main() {
  late StreamController<ProcessSignal> signals;
  late List<int> exits;
  late int quits;

  QuitSignals watch() =>
      QuitSignals(signals: [signals.stream], exitProcess: exits.add);
  Future<void> quit() async => quits++;

  setUp(() {
    signals = StreamController<ProcessSignal>.broadcast(sync: true);
    exits = [];
    quits = 0;
  });
  tearDown(() => signals.close());

  test('a signal during startup is delivered once the app can quit', () {
    fakeAsync((async) {
      final watcher = watch();
      signals.add(ProcessSignal.sigterm);
      expect(watcher.pending, isTrue);
      watcher.listen(quit);
      async.elapse(const Duration(minutes: 1));
      expect(quits, 1);
      expect(exits, isEmpty);
    });
  });

  test('a startup that never gets ready still exits', () {
    fakeAsync((async) {
      watch();
      signals.add(ProcessSignal.sigterm);
      async.elapse(const Duration(seconds: 3));
      expect(exits, [0]);
    });
  });

  test('a second signal during startup exits at once', () {
    fakeAsync((async) {
      watch();
      signals
        ..add(ProcessSignal.sigterm)
        ..add(ProcessSignal.sigint);
      expect(exits, [0]);
    });
  });

  test('a held signal does not end the process during cleanup', () {
    fakeAsync((async) {
      final watcher = watch();
      signals.add(ProcessSignal.sigterm);
      watcher.hold();
      signals.add(ProcessSignal.sigint);
      async.elapse(const Duration(minutes: 1));
      expect(exits, isEmpty);
      expect(watcher.pending, isTrue);
    });
  });

  test('dispose cancels the subscription', () async {
    final watcher = watch()..listen(quit);
    expect(signals.hasListener, isTrue);
    await watcher.dispose();
    expect(signals.hasListener, isFalse);
  });
}
