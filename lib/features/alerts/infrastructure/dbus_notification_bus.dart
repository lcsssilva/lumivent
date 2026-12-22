import 'package:dbus/dbus.dart';

import 'notification_bus.dart';

/// Real [NotificationBus]: the session bus.
///
/// The connection is created on first use and dropped after a failure, so a
/// notification daemon that starts later is found by a later notification.
class DBusNotificationBus implements NotificationBus {
  static const _name = 'org.freedesktop.Notifications';
  static const _iface = 'org.freedesktop.Notifications';

  DBusClient? _client;

  DBusRemoteObject _object() {
    final client = _client ??= DBusClient.session();
    return DBusRemoteObject(
      client,
      name: _name,
      path: DBusObjectPath('/org/freedesktop/Notifications'),
    );
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Object {
      final client = _client;
      _client = null;
      if (client != null) await client.close().catchError((Object _) {});
      rethrow;
    }
  }

  @override
  Future<List<String>> capabilities() => _guard(() async {
    final reply = await _object().callMethod(
      _iface,
      'GetCapabilities',
      const [],
      replySignature: DBusSignature('as'),
    );
    return reply.values[0].asStringArray().toList();
  });

  @override
  Future<int> notify({
    required String summary,
    required String body,
    required int urgency,
  }) => _guard(() async {
    final reply = await _object().callMethod(_iface, 'Notify', [
      DBusString('Lumivent'),
      DBusUint32(0),
      DBusString('lumivent'),
      DBusString(summary),
      DBusString(body),
      DBusArray.string(const []),
      DBusDict.stringVariant({'urgency': DBusByte(urgency)}),
      DBusInt32(-1),
    ], replySignature: DBusSignature('u'));
    return reply.values[0].asUint32();
  });

  @override
  Future<void> close() async {
    final client = _client;
    _client = null;
    await client?.close();
  }
}
