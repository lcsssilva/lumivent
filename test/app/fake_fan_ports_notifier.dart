import 'package:lumivent/app/fan_ports/fan_port_change.dart';
import 'package:lumivent/app/fan_ports/fan_ports_notifier.dart';

/// Fan-port notifier that publishes a change on demand, so the shell's
/// notification can be tested without driving sensor history.
class FakeFanPortsNotifier extends FanPortsNotifier {
  @override
  FanPortChange? build() => null;

  void publish(FanPortChange change) => state = change;
}
