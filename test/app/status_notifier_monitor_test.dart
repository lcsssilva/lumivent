import 'dart:io';

import 'package:dbus/dbus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/app/desktop/status_notifier_monitor.dart';

import 'fake_status_notifier_watcher.dart';

void main() {
  late Directory tmp;
  late DBusServer server;
  late DBusAddress address;
  late StatusNotifierMonitor monitor;
  late DBusClient panel;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('lumivent-sni-');
    server = DBusServer();
    address = await server.listenAddress(DBusAddress.unix(dir: tmp));
    monitor = StatusNotifierMonitor(connect: () => DBusClient(address));
    panel = DBusClient(address);
  });
  tearDown(() async {
    await monitor.close();
    await panel.close();
    await server.close();
    tmp.deleteSync(recursive: true);
  });

  Future<FakeStatusNotifierWatcher> startPanel({bool host = true}) async {
    final watcher = FakeStatusNotifierWatcher(hostRegistered: host);
    await panel.registerObject(watcher);
    await panel.requestName(StatusNotifierMonitor.watcherName);
    return watcher;
  }

  test('a bus without a watcher has no tray', () async {
    await monitor.start();
    expect(monitor.isAvailable, isFalse);
  });

  test('a watcher with a host is a tray', () async {
    await startPanel();
    await monitor.start();
    expect(monitor.isAvailable, isTrue);
  });

  test('a watcher that appears later and goes away is followed', () async {
    await monitor.start();
    final appeared = monitor.changes.first;
    await startPanel();
    expect(await appeared.timeout(const Duration(seconds: 5)), isTrue);

    final gone = monitor.changes.first;
    await panel.releaseName(StatusNotifierMonitor.watcherName);
    expect(await gone.timeout(const Duration(seconds: 5)), isFalse);
  });

  test('a watcher without a host shows no icons until one registers', () async {
    final watcher = await startPanel(host: false);
    await monitor.start();
    expect(monitor.isAvailable, isFalse);

    final registered = monitor.changes.first;
    await watcher.setHost(true);
    expect(await registered.timeout(const Duration(seconds: 5)), isTrue);

    final unregistered = monitor.changes.first;
    await watcher.setHost(false);
    expect(await unregistered.timeout(const Duration(seconds: 5)), isFalse);
  });
}
