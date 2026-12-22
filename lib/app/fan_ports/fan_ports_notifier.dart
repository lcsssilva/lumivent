import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/fans/fans.dart';
import '../../features/lighting/lighting.dart';
import '../../features/monitoring/monitoring.dart';
import '../../features/profiles/profiles.dart';
import 'fan_port_change.dart';
import 'fan_port_detection.dart';

/// Keeps the lighting and fan settings on the AL V2 hub port the fans are
/// plugged into: on every sensor reading it checks the tachometers
/// ([detectFanPortChange]) and, when a chain moved to another port, moves its
/// settings there too, including the ones saved in profiles; a new port is
/// added with its own settings.
///
/// The state is the last change applied, for the notification.
class FanPortsNotifier extends Notifier<FanPortChange?> {
  @override
  FanPortChange? build() {
    ref.listen(
      monitoringProvider.select((m) => m.history),
      (_, history) => _check(history),
    );
    return null;
  }

  void _check(SensorHistory history) {
    final change = detectFanPortChange(
      ports: ref.read(lightingProvider).alv2Ports,
      rpm: [
        for (var g = 0; g < LightingConfig.fanGroupSlots; g++)
          history.series(Metrics.alv2Rpm(g)),
      ],
      driven: {
        for (final g in ref.read(fansStatusProvider)?.groups ?? const [])
          if ((g.duty ?? 0) > fanStopDuty) g.group,
      },
    );
    if (change == null) return;
    final from = change.from;
    ref
        .read(lightingProvider.notifier)
        .update(
          (c) => from == null
              ? c.withFanPortAdded(change.port)
              : c.withFanPortMoved(from, change.port),
        );
    if (from != null) {
      ref.read(fansProvider.notifier).swapGroups(from, change.port);
      // Saved profiles follow the fans too, or applying an older one would
      // put a curve or an effect on the wrong fans.
      ref.read(profilesProvider.notifier).portMoved(from, change.port);
    }
    state = change;
  }
}

final fanPortsProvider = NotifierProvider<FanPortsNotifier, FanPortChange?>(
  FanPortsNotifier.new,
);
