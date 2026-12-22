import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../domain/fan_group_config.dart';
import 'fan_curve_live.dart';
import 'fan_curve_plot.dart';

class FanCurvePainter extends CustomPainter {
  FanCurvePainter(
    this.group,
    this.live,
    this.plot,
    this.dragging,
    this.strings,
    this.colors, {
    this.selected,
  });

  final FanGroupConfig group;
  final FanCurveLive live;
  final FanCurvePlot plot;
  final int? dragging;

  /// Point the keyboard edits, `null` without keyboard focus.
  final int? selected;
  final AppStrings strings;
  final LumiventColors colors;

  double _pct(num rpm) =>
      (rpm / group.size.maxRpm * 100).clamp(0, 100).toDouble();

  void _text(
    Canvas canvas,
    String s,
    Offset at, {
    Color? color,
    TextAlign align = TextAlign.left,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: 'Inter',
          color: color ?? colors.muted,
          fontSize: 11,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = switch (align) {
      TextAlign.right => -tp.width,
      TextAlign.center => -tp.width / 2,
      _ => 0.0,
    };
    tp.paint(canvas, at + Offset(dx, -tp.height / 2));
  }

  /// Starts a group of live overlays; they are drawn at half opacity when
  /// the sampling stopped. Close it with [_endLive].
  void _beginLive(Canvas canvas, Size size) {
    if (live.stale) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..color = const Color(0x80000000),
      );
    }
  }

  void _endLive(Canvas canvas) {
    if (live.stale) canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = plot.rect;
    final grid = Paint()
      ..color = colors.border
      ..strokeWidth = 1;

    // Grid and axes.
    for (var t = 0; t <= 100; t += 10) {
      canvas.drawLine(
        Offset(plot.x(t.toDouble()), r.top),
        Offset(plot.x(t.toDouble()), r.bottom),
        grid,
      );
      _text(
        canvas,
        '$t',
        Offset(plot.x(t.toDouble()), r.bottom + 12),
        align: TextAlign.center,
      );
    }
    _text(canvas, '°C', Offset(r.right + 20, r.bottom + 12));
    for (var p = 0; p <= 100; p += 25) {
      final y = plot.y(p.toDouble());
      canvas.drawLine(Offset(r.left, y), Offset(r.right, y), grid);
      _text(canvas, '$p %', Offset(r.left - 6, y), align: TextAlign.right);
      _text(
        canvas,
        strings.grouped((group.size.maxRpm * p / 100).round()),
        Offset(r.right + 6, y),
      );
    }
    _text(canvas, 'RPM', Offset(r.right + 6, r.top - 16), color: colors.muted);

    canvas.save();
    canvas.clipRect(r.inflate(2));

    // 60-second history: thin trace (temperature × RPM).
    _beginLive(canvas, size);
    if (live.trace.length > 1) {
      final path = Path();
      for (final (i, s) in live.trace.indexed) {
        final o = Offset(plot.x(s.temp.clamp(0, 100)), plot.y(_pct(s.rpm)));
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = colors.ok.withValues(alpha: .45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    _endLive(canvas);

    // Effective curve (with automatic endpoints and the start/stop step).
    final phases = group.phases;
    if (phases.isNotEmpty) {
      final curve = Path();
      for (final (i, ph) in phases.indexed) {
        final o = Offset(plot.x(ph.temp), plot.y(_pct(ph.rpm)));
        i == 0 ? curve.moveTo(o.dx, o.dy) : curve.lineTo(o.dx, o.dy);
      }
      final fill = Path.from(curve)
        ..lineTo(plot.x(phases.last.temp), r.bottom)
        ..lineTo(plot.x(phases.first.temp), r.bottom)
        ..close();
      canvas.drawPath(
        fill,
        Paint()..color = colors.accent.withValues(alpha: .10),
      );
      canvas.drawPath(
        curve,
        Paint()
          ..color = colors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Current temperature.
    _beginLive(canvas, size);
    final t = live.temp;
    if (t != null) {
      final x = plot.x(t.clamp(0, 100));
      canvas.drawLine(
        Offset(x, r.top),
        Offset(x, r.bottom),
        Paint()
          ..color = colors.warn.withValues(alpha: .7)
          ..strokeWidth = 1.5,
      );
    }
    _endLive(canvas);
    canvas.restore();

    _beginLive(canvas, size);
    if (t != null && live.tempLabel != null) {
      final x = plot.x(t.clamp(0, 100));
      _text(
        canvas,
        live.tempLabel!,
        Offset(x, r.top - 16),
        color: colors.warn,
        align: TextAlign.center,
      );
    }

    _endLive(canvas);

    // Editable points.
    for (final (i, p) in group.points.indexed) {
      final o = plot.toOffset(p);
      final active = dragging == i || selected == i;
      if (selected == i) {
        canvas.drawCircle(
          o,
          11,
          Paint()
            ..color = colors.accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      canvas.drawCircle(o, active ? 9 : 7, Paint()..color = colors.surface);
      canvas.drawCircle(
        o,
        active ? 7 : 5.5,
        Paint()..color = active ? colors.accentHover : colors.accent,
      );
    }

    // Current RPM and label.
    _beginLive(canvas, size);
    final rpm = live.rpm;
    if (t != null && rpm != null) {
      final o = Offset(plot.x(t.clamp(0, 100)), plot.y(_pct(rpm)));
      canvas.drawCircle(o, 5, Paint()..color = colors.ok);
      canvas.drawCircle(
        o,
        5,
        Paint()
          ..color = colors.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      final label = strings.fans.dutyAndRpm(
        live.duty?.toString() ?? '—',
        strings.grouped(rpm.round()),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: 'Inter',
            color: colors.text,
            fontSize: 11.5,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final box = Size(tp.width + 16, tp.height + 8);
      var left = o.dx + 12;
      if (left + box.width > r.right) left = o.dx - 12 - box.width;
      final top = (o.dy - box.height - 10).clamp(r.top, r.bottom - box.height);
      final rect = Rect.fromLTWH(left, top, box.width, box.height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()..color = colors.surface2,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()
          ..color = colors.border
          ..style = PaintingStyle.stroke,
      );
      tp.paint(canvas, rect.topLeft + const Offset(8, 4));
    }
    _endLive(canvas);
  }

  @override
  bool shouldRepaint(FanCurvePainter old) => true;
}
