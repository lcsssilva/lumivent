import 'package:flutter_riverpod/misc.dart' show Override;

import 'application/autostart_notifier.dart';
import 'application/diagnostics_providers.dart';
import 'infrastructure/linux_diagnostics.dart';
import 'infrastructure/simulated_autostart.dart';
import 'infrastructure/systemd_autostart.dart';

/// Module composition: connects ports to implementations.
abstract final class SystemModule {
  /// [executable]: binary that autostart will launch. With [simulated],
  /// autostart changes nothing on the system.
  static List<Override> overrides({
    required String executable,
    bool simulated = false,
  }) => [
    autostartServiceProvider.overrideWithValue(
      simulated
          ? SimulatedAutostart()
          : SystemdAutostart(executable: executable),
    ),
    environmentDiagnosticsProvider.overrideWithValue(const LinuxDiagnostics()),
  ];
}
