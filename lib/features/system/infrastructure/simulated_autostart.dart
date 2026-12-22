import '../domain/autostart/autostart_service.dart';
import '../domain/autostart/autostart_state.dart';

/// Autostart of the simulated backend: the choice is kept in memory and
/// nothing changes on the system.
class SimulatedAutostart implements AutostartService {
  bool _enabled = false;

  @override
  String get location => '-';

  @override
  Future<AutostartState> status() async =>
      AutostartState(enabled: _enabled, stale: false);

  @override
  Future<void> enable() async => _enabled = true;

  @override
  Future<void> disable() async => _enabled = false;
}
