import 'dart:async';

import 'package:dbus/dbus.dart';
import 'package:flutter/foundation.dart';

/// Tells whether tray icons are visible anywhere: a StatusNotifierWatcher owns
/// its name on the session bus and reports a registered host (the panel).
///
/// Only the KDE name is checked: it is the one every desktop implements and the
/// one the native tray re-registers with when it reappears.
class StatusNotifierMonitor {
  StatusNotifierMonitor({this._connect = DBusClient.session});

  static const watcherName = 'org.kde.StatusNotifierWatcher';
  static const _watcherPath = '/StatusNotifierWatcher';

  final DBusClient Function() _connect;
  final _changes = StreamController<bool>.broadcast();
  final _subscriptions = <StreamSubscription<Object?>>[];
  DBusClient? _client;
  Future<void> _queue = Future.value();
  bool _available = false;
  bool _closed = false;

  bool get isAvailable => _available;

  /// Emits each time [isAvailable] changes.
  Stream<bool> get changes => _changes.stream;

  /// Subscribes to watcher and host changes and reads the current state.
  Future<void> start() {
    final client = _client = _connect();
    void listen<T>(Stream<T> stream, bool Function(T event) relevant) {
      _subscriptions.add(
        stream.listen(
          (event) {
            if (relevant(event)) unawaited(_refresh());
          },
          onError: (Object error) =>
              debugPrint('tray watcher signals failed: $error'),
        ),
      );
    }

    listen(client.nameOwnerChanged, (event) => event.name == watcherName);
    for (final signal in const [
      'StatusNotifierHostRegistered',
      'StatusNotifierHostUnregistered',
    ]) {
      listen(
        DBusSignalStream(
          client,
          interface: watcherName,
          name: signal,
          path: DBusObjectPath(_watcherPath),
        ),
        (_) => true,
      );
    }
    return _refresh();
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _client?.close();
    await _changes.close();
  }

  /// Queries in order, so a slow older answer never overwrites a newer one.
  Future<void> _refresh() => _queue = _queue.then((_) async {
    if (_closed) return;
    var available = false;
    try {
      available = await _query(_client!);
    } on Object catch (error) {
      debugPrint('could not look for a system tray: $error');
    }
    if (_closed || available == _available) return;
    _available = available;
    _changes.add(available);
  });

  Future<bool> _query(DBusClient client) async {
    if (!await client.nameHasOwner(watcherName)) return false;
    final watcher = DBusRemoteObject(
      client,
      name: watcherName,
      path: DBusObjectPath(_watcherPath),
    );
    try {
      final host = await watcher.getProperty(
        watcherName,
        'IsStatusNotifierHostRegistered',
        signature: DBusSignature('b'),
      );
      return host.asBoolean();
    } on DBusMethodResponseException catch (error) {
      // A watcher that does not answer the property still shows icons.
      debugPrint('tray watcher does not report its host: $error');
      return true;
    }
  }
}
