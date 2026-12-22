// Quit on signals, and what the window does with and without a visible tray.
// The window, the tray icon, and the panel are fakes; no real signal is sent.
import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/desktop/desktop_actions.dart';
import 'package:lumivent/app/desktop/desktop_integration.dart';
import 'package:lumivent/app/desktop/quit_signals.dart';
import 'package:lumivent/core/engine/engine_api.dart';
import 'package:lumivent/core/persistence/config_store.dart';
import 'package:lumivent/features/lighting/lighting.dart';

import '../fake_engine.dart';
import 'app_container.dart';
import 'fake_autostart.dart';
import 'fake_config_store.dart';
import 'fake_desktop_tray.dart';
import 'fake_desktop_window.dart';
import 'fake_status_notifier_monitor.dart';
import 'hanging_engine.dart';

void main() {
  late Directory tmp;
  late ConfigStore store;
  late FakeDesktopWindow window;
  late FakeDesktopTray tray;
  late FakeStatusNotifierMonitor panel;
  late StreamController<ProcessSignal> signals;
  late List<int> exits;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-lifecycle-');
    store = await ConfigStore.open(tmp);
    window = FakeDesktopWindow();
    tray = FakeDesktopTray();
    panel = FakeStatusNotifierMonitor();
    signals = StreamController<ProcessSignal>.broadcast(sync: true);
    exits = [];
  });
  tearDown(() async {
    await signals.close();
    tmp.deleteSync(recursive: true);
  });

  (ProviderContainer, DesktopIntegration) build([
    EngineApi? engine,
    ConfigStore? config,
  ]) {
    late final DesktopIntegration desktop;
    final container = appContainer(
      config ?? store,
      engine ?? FakeEngine(),
      FakeAutostart(),
      desktop: () => desktop,
    );
    desktop = DesktopIntegration(
      container,
      window: window,
      tray: tray,
      monitor: panel,
      quitSignals: QuitSignals(
        signals: [signals.stream],
        exitProcess: exits.add,
      ),
      exitProcess: exits.add,
    );
    return (container, desktop);
  }

  test('SIGTERM saves the pending change and quits in order', () async {
    final (container, desktop) = build();
    addTearDown(container.dispose);
    await desktop.init(startMinimized: false);
    container
        .read(lightingProvider.notifier)
        .update((c) => c.copyWith(brightness: 0.25));
    expect(store.file.existsSync(), isFalse);

    signals.add(ProcessSignal.sigterm);
    await pumpEventQueue();
    await store.flush();
    await pumpEventQueue();

    expect(store.file.readAsStringSync(), contains('"brightness": 0.25'));
    expect(tray.disposed, isTrue);
    expect(panel.closed, isTrue);
    expect(window.destroys, 1);
    expect(exits, [0]);
  });

  test('repeated signals and Quit run the shutdown once', () {
    fakeAsync((async) {
      final engine = HangingEngine();
      final (_, desktop) = build(engine);
      unawaited(desktop.init(startMinimized: false));
      async.flushMicrotasks();

      signals
        ..add(ProcessSignal.sigterm)
        ..add(ProcessSignal.sigterm);
      tray.quit!();
      unawaited(desktop.quit());
      async.flushMicrotasks();

      expect(engine.shutdowns, 1);
      expect(exits, isEmpty);
    });
  });

  test('a shutdown step that fails does not stop the next ones', () async {
    final (container, desktop) = build(
      HangingEngine(failure: StateError('engine gone')),
    );
    addTearDown(container.dispose);
    await desktop.init(startMinimized: false);

    await desktop.quit();

    expect(window.destroys, 1);
    expect(exits, [0]);
  });

  test('a hung engine is given up on and the rest still runs', () {
    fakeAsync((async) {
      final config = FakeConfigStore();
      final (_, desktop) = build(HangingEngine(), config);
      unawaited(desktop.init(startMinimized: false));
      async.flushMicrotasks();

      signals.add(ProcessSignal.sigterm);
      async.elapse(DesktopIntegration.engineStopTimeout);

      expect(config.flushes, 1);
      expect(window.destroys, 1);
      expect(exits, [0]);
    });
  });

  test('a step that never finishes ends at the deadline', () {
    fakeAsync((async) {
      final (_, desktop) = build(null, FakeConfigStore(flushHangs: true));
      unawaited(desktop.init(startMinimized: false));
      async.flushMicrotasks();

      signals.add(ProcessSignal.sigterm);
      async.elapse(
        DesktopIntegration.quitTimeout - const Duration(milliseconds: 1),
      );
      expect(exits, isEmpty);
      async.elapse(const Duration(milliseconds: 1));

      expect(exits, [0]);
    });
  });

  test('release leaves the signals to the startup cleanup', () async {
    final (container, desktop) = build();
    addTearDown(container.dispose);
    await desktop.init(startMinimized: false);
    await desktop.release();
    // Released last, after the engine, by whoever created them.
    expect(signals.hasListener, isTrue);
    expect(panel.closed, isTrue);
  });

  test('closing hides the window while a panel shows the icon', () async {
    final (container, desktop) = build();
    addTearDown(container.dispose);
    await desktop.init(startMinimized: false);

    desktop.onWindowClose();
    await pumpEventQueue();

    expect(window.visible, isFalse);
    expect(exits, isEmpty);
  });

  test('closing without a panel quits instead of hiding', () async {
    panel = FakeStatusNotifierMonitor(available: false);
    final (container, desktop) = build();
    addTearDown(container.dispose);
    await desktop.init(startMinimized: false);
    expect(desktop.trayAvailable, isFalse);

    desktop.onWindowClose();
    await pumpEventQueue();
    await store.flush();
    await pumpEventQueue();

    expect(window.destroys, 1);
    expect(exits, [0]);
  });

  test('--minimized waits for a late panel', () {
    fakeAsync((async) {
      panel = FakeStatusNotifierMonitor(available: false);
      window.visible = false;
      final (_, desktop) = build();
      unawaited(desktop.init(startMinimized: true));
      async.elapse(const Duration(seconds: 2));
      expect(window.shows, 0);

      panel.setAvailable(true);
      async.elapse(const Duration(minutes: 1));
      expect(window.shows, 0);
      expect(desktop.trayAvailable, isTrue);
    });
  });

  test('--minimized shows the window when no panel comes', () {
    fakeAsync((async) {
      panel = FakeStatusNotifierMonitor(available: false);
      window.visible = false;
      final (_, desktop) = build();
      unawaited(desktop.init(startMinimized: true));
      async.elapse(DesktopIntegration.startupTrayWait);
      expect(window.visible, isTrue);
    });
  });

  test('a hidden window comes back when its panel goes away', () {
    fakeAsync((async) {
      final (_, desktop) = build();
      unawaited(desktop.init(startMinimized: false));
      async.flushMicrotasks();
      desktop.onWindowClose();
      async.flushMicrotasks();

      panel.setAvailable(false);
      async.elapse(DesktopIntegration.trayLossGrace);

      expect(window.visible, isTrue);
    });
  });

  test('a panel restart does not flash the hidden window', () {
    fakeAsync((async) {
      final (_, desktop) = build();
      unawaited(desktop.init(startMinimized: false));
      async.flushMicrotasks();
      desktop.onWindowClose();
      async.flushMicrotasks();

      panel.setAvailable(false);
      async.elapse(const Duration(seconds: 2));
      panel.setAvailable(true);
      async.elapse(const Duration(minutes: 1));

      expect(window.shows, 0);
    });
  });

  test('the settings state follows the panel', () async {
    final (container, desktop) = build();
    addTearDown(container.dispose);
    await desktop.init(startMinimized: false);
    container.listen(trayAvailableProvider, (_, _) {});
    expect(container.read(trayAvailableProvider), isTrue);

    panel.setAvailable(false);

    expect(container.read(trayAvailableProvider), isFalse);
  });
}
