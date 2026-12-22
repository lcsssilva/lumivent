part of 'fan_curve_editor.dart';

class _FanCurveEditorState extends State<FanCurveEditor> {
  static const _hitRadius = 14.0;
  static const _keyStep = 1.0;
  static const _largeKeyStep = 5.0;

  /// Temperature and speed direction of each arrow key.
  static final _arrows = <LogicalKeyboardKey, (int, int)>{
    LogicalKeyboardKey.arrowLeft: (-1, 0),
    LogicalKeyboardKey.arrowRight: (1, 0),
    LogicalKeyboardKey.arrowUp: (0, 1),
    LogicalKeyboardKey.arrowDown: (0, -1),
  };

  final _focus = FocusNode(debugLabel: 'fan-curve-editor');
  int? _dragging;
  Offset _doubleTapAt = Offset.zero;

  /// Point the keyboard edits; may exceed the current number of points.
  int _selected = 0;

  /// An arrow key is down and its move is not saved yet.
  bool _unsaved = false;

  int get _selectedIndex => math.min(_selected, widget.group.points.length - 1);

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  int? _hit(FanCurvePlot plot, Offset p) {
    final pts = widget.group.points;
    int? best;
    var bestDist = _hitRadius;
    for (final (i, pt) in pts.indexed) {
      final d = (plot.toOffset(pt) - p).distance;
      if (d <= bestDist) {
        best = i;
        bestDist = d;
      }
    }
    return best;
  }

  /// Hands [next] to the owner; `false` when the edit changed nothing.
  bool _apply(FanGroupConfig next) {
    if (identical(next, widget.group)) return false;
    widget.onChanged(next);
    return true;
  }

  void _down(FanCurvePlot plot, Offset p) {
    final hit = _hit(plot, p);
    _dragging = hit;
    if (hit != null) setState(() => _selected = hit);
    _focus.requestFocus();
  }

  void _move(FanCurvePlot plot, int index, Offset p) => _apply(
    widget.group.movePoint(
      index,
      temp: plot.tempAt(p.dx),
      percent: plot.percentAt(p.dy),
    ),
  );

  void _add(FanCurvePlot plot, Offset p) {
    if (_hit(plot, p) != null) return;
    final next = widget.group.addPoint(plot.tempAt(p.dx), plot.percentAt(p.dy));
    if (_apply(next)) widget.onCommit();
  }

  void _remove(FanCurvePlot plot, Offset p) {
    final i = _hit(plot, p);
    if (i != null && _apply(widget.group.removePoint(i))) widget.onCommit();
  }

  void _endDrag() {
    if (_dragging != null) {
      _dragging = null;
      widget.onCommit();
    }
  }

  void _saveKeyMoves() {
    if (!_unsaved) return;
    _unsaved = false;
    widget.onCommit();
  }

  void _onFocusChange(bool focused) {
    if (!focused) {
      _saveKeyMoves();
    } else if (HardwareKeyboard.instance.isLogicalKeyPressed(
      LogicalKeyboardKey.tab,
    )) {
      // Entering backwards starts at the last point.
      _selected = HardwareKeyboard.instance.isShiftPressed
          ? widget.group.points.length - 1
          : 0;
    }
    if (mounted) setState(() {});
  }

  /// Arrows move the selected point (Shift: 5 units), Tab and Shift+Tab walk
  /// the points and leave the chart at either end, Insert or + adds a point
  /// and Delete or Backspace removes it. Keys with Ctrl, Alt, or Meta are left
  /// to the app shortcuts.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!widget.enabled) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (event is KeyUpEvent) {
      if (!_arrows.containsKey(key)) return KeyEventResult.ignored;
      _saveKeyMoves();
      return KeyEventResult.handled;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final index = _selectedIndex;
    if (key == LogicalKeyboardKey.tab) {
      final next = index + (keyboard.isShiftPressed ? -1 : 1);
      if (next < 0 || next >= widget.group.points.length) {
        return KeyEventResult.ignored;
      }
      setState(() => _selected = next);
      return KeyEventResult.handled;
    }
    if (_arrows[key] case (final dx, final dy)) {
      final step = keyboard.isShiftPressed ? _largeKeyStep : _keyStep;
      final point = widget.group.points[index];
      final next = widget.group.movePoint(
        index,
        temp: point.temp + dx * step,
        percent: point.percent + dy * step,
      );
      if (_apply(next)) _unsaved = true;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.insert ||
        key == LogicalKeyboardKey.numpadAdd ||
        event.character == '+') {
      _insert(index);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.delete ||
        key == LogicalKeyboardKey.backspace) {
      if (_apply(widget.group.removePoint(index))) widget.onCommit();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _insert(int index) {
    final point = widget.group.suggestedPoint(index);
    if (point == null) return;
    final next = widget.group.addPoint(point.temp, point.percent);
    if (!_apply(next)) return;
    setState(() => _selected = next.points.indexOf(point));
    widget.onCommit();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final points = widget.group.points;
    final index = _selectedIndex;
    final focused = _focus.hasFocus;
    return Semantics(
      container: true,
      liveRegion: focused,
      label: strings.fans.curvePoint(
        index + 1,
        points.length,
        points[index].temp.round(),
        points[index].percent.round(),
      ),
      child: Focus(
        focusNode: _focus,
        canRequestFocus: widget.enabled,
        onKeyEvent: _onKey,
        onFocusChange: _onFocusChange,
        child: Container(
          height: widget.height,
          foregroundDecoration: BoxDecoration(
            border: Border.all(
              color: focused ? context.colors.accent : Colors.transparent,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(WeSizes.radius),
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final plot = FanCurvePlot(Size(c.maxWidth, widget.height));
              final enabled = widget.enabled;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanDown: enabled ? (d) => _down(plot, d.localPosition) : null,
                onPanUpdate: enabled
                    ? (d) {
                        final i = _dragging;
                        if (i != null) _move(plot, i, d.localPosition);
                      }
                    : null,
                // A drag in progress when the hub is lost must still end, or
                // the curve already applied would never be saved.
                onPanEnd: enabled || _dragging != null
                    ? (_) => _endDrag()
                    : null,
                onPanCancel: enabled || _dragging != null ? _endDrag : null,
                onDoubleTapDown: enabled
                    ? (d) => _doubleTapAt = d.localPosition
                    : null,
                onDoubleTap: enabled ? () => _add(plot, _doubleTapAt) : null,
                onSecondaryTapDown: enabled
                    ? (d) => _remove(plot, d.localPosition)
                    : null,
                child: CustomPaint(
                  size: Size(c.maxWidth, widget.height),
                  painter: FanCurvePainter(
                    widget.group,
                    widget.live,
                    plot,
                    _dragging,
                    strings,
                    context.colors,
                    selected: focused ? index : null,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
