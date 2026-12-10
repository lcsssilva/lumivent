import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings_scope.dart';
import '../../../core/ui/status_pill.dart';
import '../../../core/ui/lumivent_colors.dart';
import '../../../core/ui/we_sizes.dart';
import '../../../features/lighting/lighting.dart';
import '../../../features/monitoring/monitoring.dart';
import '../../../features/preferences/preferences.dart';
import '../../navigation/app_route.dart';

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.route,
    required this.latestSensors,
    this.sensorsStale = false,
    required this.temperatureUnit,
    required this.argbOff,
    required this.simulated,
    required this.onRoute,
    required this.onArgbOff,
  });

  final AppRoute route;

  /// Latest sensor reading, `null` before the first one.
  final SensorSample? latestSensors;

  /// Sampling stopped: the readings are old.
  final bool sensorsStale;
  final TemperatureUnit temperatureUnit;

  /// Whether all ARGB is off.
  final bool argbOff;

  /// Whether the simulated backend is answering (no hardware is touched).
  final bool simulated;
  final ValueChanged<AppRoute> onRoute;

  /// Turns all ARGB off (`true`) or back on (`false`).
  final ValueChanged<bool> onArgbOff;

  @override
  Widget build(BuildContext context) {
    final s = context.strings.shell;
    return Container(
      height: WeSizes.topbarHeight,
      padding: const EdgeInsets.symmetric(horizontal: WeSizes.unit * 3),
      decoration: BoxDecoration(
        color: context.colors.bg,
        border: Border(bottom: BorderSide(color: context.colors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  route.label(context.strings),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  route.subtitle(context.strings),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.colors.muted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          TopbarSensors(
            latest: latestSensors,
            unit: temperatureUnit,
            stale: sensorsStale,
          ),
          if (simulated) ...[
            const SizedBox(width: WeSizes.unit * 2),
            Tooltip(
              message: s.simulatedDataHint,
              child: StatusPill(
                label: s.simulatedData,
                color: context.colors.warn,
              ),
            ),
          ],
          const SizedBox(width: WeSizes.unit * 3),
          ArgbToggle(off: argbOff, onChanged: onArgbOff),
          const SizedBox(width: WeSizes.unit),
          IconButton(
            tooltip: s.settingsTooltip,
            icon: const Icon(Icons.settings_outlined),
            color: route == AppRoute.settings
                ? context.colors.accentHover
                : context.colors.muted,
            onPressed: () => onRoute(AppRoute.settings),
          ),
        ],
      ),
    );
  }
}
