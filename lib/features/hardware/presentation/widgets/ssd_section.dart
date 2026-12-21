import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../preferences/preferences.dart';
import '../../../monitoring/monitoring.dart';
import '../../../../core/ui/no_reading.dart';
import 'ssd_row.dart';
import 'ssd_smart_banner.dart';

/// SSD tool: health and SMART data for each NVMe drive.
class SsdSection extends StatelessWidget {
  const SsdSection({
    super.key,
    required this.ssds,
    required this.readAt,
    required this.latest,
    required this.unit,
  });

  /// `null` until the first SSD reading.
  final List<SsdInfo>? ssds;
  final DateTime? readAt;

  /// Latest sensor reading, for the live drive temperatures.
  final SensorSample? latest;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final ssds = this.ssds;
    final readAt = this.readAt;
    final latest = this.latest;
    final strings = context.strings;
    final s = strings.monitoring;
    final missingSmart =
        ssds?.where((ssd) => ssd.smart == null).toList() ?? const [];
    return WeCard(
      title: s.storage,
      trailing: readAt == null
          ? null
          : Text(
              s.ssdRefreshedAt(_hms(readAt)),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.colors.muted),
            ),
      child: switch (ssds) {
        null => NoReading(s.readingSsds),
        [] => NoReading(s.noNvme),
        _ => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (missingSmart.isNotEmpty) SsdSmartBanner(missingSmart),
            for (final (index, ssd) in ssds.indexed) ...[
              if (index > 0) const Divider(height: 1),
              SsdRow(
                ssd,
                liveTemp: latest?[Metrics.ssdTemp(ssd.controller)],
                unit: unit,
              ),
            ],
          ],
        ),
      },
    );
  }
}

String _hms(DateTime time) => [
  time.hour,
  time.minute,
  time.second,
].map((value) => '$value'.padLeft(2, '0')).join(':');
