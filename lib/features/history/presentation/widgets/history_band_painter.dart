import 'package:material_ui/material_ui.dart';

import '../../../monitoring/monitoring.dart' show SensorTrend, SensorTrendPoint;

/// Paints the minimum-to-maximum band of each bucket with the average line on
/// top. Time maps linearly onto the width from [windowStart] to [windowEnd],
/// and a stretch without buckets stays empty: runs of consecutive buckets are
/// drawn apart, never joined across a gap.
class HistoryBandPainter extends CustomPainter {
  HistoryBandPainter({
    required this.points,
    required this.windowStart,
    required this.windowEnd,
    required this.color,
  });

  final List<SensorTrendPoint> points;
  final DateTime windowStart;
  final DateTime windowEnd;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final span = windowEnd.difference(windowStart).inMilliseconds;
    if (points.isEmpty || span <= 0) return;
    var lo = points.map((p) => p.stats.min).reduce((a, b) => a < b ? a : b);
    var hi = points.map((p) => p.stats.max).reduce((a, b) => a > b ? a : b);
    if (hi - lo < 1e-9) {
      lo -= 1;
      hi += 1;
    }
    const pad = 3.0;
    double y(double v) =>
        pad + (size.height - 2 * pad) * (1 - (v - lo) / (hi - lo));
    double x(DateTime t) =>
        (t.difference(windowStart).inMilliseconds / span * size.width).clamp(
          0.0,
          size.width,
        );

    final band = Paint()..color = color.withValues(alpha: .22);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = color;

    for (final run in _runs()) {
      if (run.length == 1) {
        final p = run.single;
        final left = x(p.start);
        final right = x(p.start.add(SensorTrend.bucketWidth));
        final width = right - left < 3 ? 3.0 : right - left;
        final top = y(p.stats.max);
        final bottom = y(p.stats.min);
        canvas
          ..drawRect(
            Rect.fromLTWH(
              left,
              top,
              width,
              bottom - top < 2 ? 2 : bottom - top,
            ),
            band,
          )
          ..drawCircle(Offset(left + width / 2, y(p.stats.average)), 2, dot);
        continue;
      }
      final center = SensorTrend.bucketWidth ~/ 2;
      final upper = [
        for (final p in run) Offset(x(p.start.add(center)), y(p.stats.max)),
      ];
      final lower = [
        for (final p in run.reversed)
          Offset(x(p.start.add(center)), y(p.stats.min)),
      ];
      final area = Path()..moveTo(upper.first.dx, upper.first.dy);
      for (final o in [...upper.skip(1), ...lower]) {
        area.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(area..close(), band);
      final average = Path();
      for (final (i, p) in run.indexed) {
        final o = Offset(x(p.start.add(center)), y(p.stats.average));
        i == 0 ? average.moveTo(o.dx, o.dy) : average.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(average, line);
    }
  }

  /// The points split wherever a bucket is missing between two of them.
  List<List<SensorTrendPoint>> _runs() {
    final runs = <List<SensorTrendPoint>>[];
    for (final p in points) {
      final last = runs.lastOrNull?.last;
      if (last != null && p.start.difference(last.start) <= _contiguous) {
        runs.last.add(p);
      } else {
        runs.add([p]);
      }
    }
    return runs;
  }

  static final _contiguous = SensorTrend.bucketWidth * 1.5;

  @override
  bool shouldRepaint(HistoryBandPainter old) =>
      old.color != color ||
      old.windowStart != windowStart ||
      old.windowEnd != windowEnd ||
      old.points.length != points.length ||
      (points.isNotEmpty && old.points.last.stats != points.last.stats);
}
