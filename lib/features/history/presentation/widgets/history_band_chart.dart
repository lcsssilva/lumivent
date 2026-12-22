import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/lumivent_colors.dart';
import '../../../monitoring/monitoring.dart' show SensorTrendPoint;
import 'history_band_painter.dart';

/// Chart of one metric: the minimum-to-maximum band of each bucket with the
/// average line, over the time span [windowStart] to [windowEnd]. Time
/// without readings is left blank.
class HistoryBandChart extends StatelessWidget {
  const HistoryBandChart({
    super.key,
    required this.points,
    required this.windowStart,
    required this.windowEnd,
    required this.description,
    this.height = 56,
  });

  final List<SensorTrendPoint> points;
  final DateTime windowStart;
  final DateTime windowEnd;

  /// What the chart shows, for screen readers.
  final String description;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: description,
    image: true,
    child: ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: HistoryBandPainter(
            points: points,
            windowStart: windowStart,
            windowEnd: windowEnd,
            color: context.colors.accent,
          ),
        ),
      ),
    ),
  );
}
