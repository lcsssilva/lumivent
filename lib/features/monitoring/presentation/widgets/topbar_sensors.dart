import 'package:material_ui/material_ui.dart';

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

  /// Sampling stopped: the values are old, so they are dimmed.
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

    final items = [
      ('CPU', text(Metrics.cpuTctl)),
      ('GPU', text(Metrics.gpuEdge)),
    ].where((e) => e.$2 != null);
    if (items.isEmpty) return const SizedBox.shrink();
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, (label, shown)) in items.indexed) ...[
          if (i > 0) const SizedBox(width: WeSizes.unit * 2),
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
      ],
    );

    if (!stale) return row;
    return Tooltip(
      message: strings.staleReadings,
      child: Opacity(opacity: .5, child: row),
    );
  }
}
