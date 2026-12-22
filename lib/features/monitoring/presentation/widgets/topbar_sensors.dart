import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/stale_mark.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../preferences/preferences.dart';
import '../../domain/metrics.dart';
import '../sensor_format.dart';
import '../../domain/sensor_sample.dart';

/// "CPU 52 °C · GPU 44 °C" in the top bar on every page.
class TopbarSensors extends StatelessWidget {
  const TopbarSensors({
    super.key,
    required this.latest,
    required this.unit,
    this.stale = false,
  });

  /// Latest sensor reading, `null` before the first one.
  final SensorSample? latest;
  final TemperatureUnit unit;

  /// Sampling stopped: the values are old, so they are marked.
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final latest = this.latest;
    final strings = context.strings.monitoring;
    String? text(String id) {
      final c = latest?[id];
      if (c != null) return formatTemp(c, unit);
      return (latest?.isInvalid(id) ?? false) ? strings.invalidReading : null;
    }

    // The same sensors as the headlines of the dashboard cards.
    final items = [
      ('CPU', strings.cpuSource, text(Metrics.cpuTctl)),
      ('GPU', strings.gpuSource, text(Metrics.gpuJunction)),
    ].where((e) => e.$3 != null);
    if (items.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (stale) ...[
          StaleMark(strings.staleReadings),
          const SizedBox(width: WeSizes.unit),
        ],
        for (final (i, (label, source, shown)) in items.indexed) ...[
          if (i > 0) const SizedBox(width: WeSizes.unit * 2),
          Tooltip(
            message: source,
            child: Semantics(
              label: '$source: $shown',
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: context.colors.muted),
                  ),
                  const SizedBox(width: WeSizes.unit / 2),
                  Text(
                    shown!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
