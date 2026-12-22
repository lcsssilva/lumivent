import 'package:dbus/dbus.dart';
import 'package:lumivent/app/desktop/status_notifier_monitor.dart';

/// The panel side of the tray protocol, on a private test bus.
class FakeStatusNotifierWatcher extends DBusObject {
  FakeStatusNotifierWatcher({this.hostRegistered = true})
    : super(DBusObjectPath('/StatusNotifierWatcher'));

  bool hostRegistered;

  Future<void> setHost(bool registered) async {
    hostRegistered = registered;
    await emitSignal(
      StatusNotifierMonitor.watcherName,
      registered
          ? 'StatusNotifierHostRegistered'
          : 'StatusNotifierHostUnregistered',
    );
  }

  @override
  Future<DBusMethodResponse> getProperty(String interface, String name) async =>
      name == 'IsStatusNotifierHostRegistered'
      ? DBusGetPropertyResponse(DBusBoolean(hostRegistered))
      : DBusMethodErrorResponse.unknownProperty();
}
