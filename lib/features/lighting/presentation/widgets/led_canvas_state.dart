part of 'led_canvas.dart';

class _LedCanvasState extends State<LedCanvas> {
  static const _keyStep = 1.0;
  static const _largeKeyStep = 10.0;

  /// Horizontal and vertical direction of each arrow key.
  static final _arrows = <LogicalKeyboardKey, (int, int)>{
    LogicalKeyboardKey.arrowLeft: (-1, 0),
    LogicalKeyboardKey.arrowRight: (1, 0),
    LogicalKeyboardKey.arrowUp: (0, -1),
    LogicalKeyboardKey.arrowDown: (0, 1),
  };

  /// Every pointer but the trackpad gesture: two fingers on a trackpad scroll
  /// the page, like the wheel; click-and-drag arrives as a mouse.
  static final _dragDevices = {...PointerDeviceKind.values}
    ..remove(PointerDeviceKind.trackpad);

  final _focus = FocusNode(debugLabel: 'led-canvas');
  LightDeviceId? _drag;
  bool _resizing = false;
  Offset _start = Offset.zero;
  CanvasRect _startRect = const CanvasRect(0, 0, 1, 1);

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// The selected device when it is drawn on the canvas.
  LightDeviceId? get _editable {
    final id = widget.selected;
    return id != null && onCanvas(widget.config, id) ? id : null;
  }

  /// Without an editable device the arrows keep their default behavior, and so
  /// does anything with Alt or Meta (the app shortcuts).
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final id = _editable;
    final arrow = _arrows[event.logicalKey];
    final keyboard = HardwareKeyboard.instance;
    if (id == null ||
        arrow == null ||
        event is KeyUpEvent ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final step = keyboard.isShiftPressed ? _largeKeyStep : _keyStep;
    final (dx, dy) = (arrow.$1 * step, arrow.$2 * step);
    final r = widget.config.device(id).placement;
    final next = keyboard.isControlPressed
        ? r.resizedBy(dx, dy)
        : r.movedBy(dx, dy);
    if (next != r) widget.onPlace(id, next);
    return KeyEventResult.handled;
  }

  LightDeviceId? _hit(Offset p, double scale) {
    final cx = p.dx / scale, cy = p.dy / scale;
    for (final id in LightDeviceId.values.reversed) {
      if (!onCanvas(widget.config, id)) continue;
      final r = widget.config.device(id).placement;
      if (cx >= r.x && cx <= r.right && cy >= r.y && cy <= r.bottom) return id;
    }
    return null;
  }

  bool _onHandle(LightDeviceId id, Offset p, double scale) {
    final r = widget.config.device(id).placement;
    return (p.dx - r.right * scale).abs() <= _handlePx &&
        (p.dy - r.bottom * scale).abs() <= _handlePx;
  }

  void _panStart(Offset p, double scale) {
    final sel = widget.selected;
    LightDeviceId? id;
    var resizing = false;
    if (sel != null &&
        onCanvas(widget.config, sel) &&
        _onHandle(sel, p, scale)) {
      id = sel;
      resizing = true;
    } else {
      id = _hit(p, scale);
    }
    _focus.requestFocus();
    _drag = id;
    _resizing = resizing;
    _start = p;
    if (id != null) {
      _startRect = widget.config.device(id).placement;
      widget.onSelect(id);
    }
  }

  void _panUpdate(Offset p, double scale) {
    final id = _drag;
    if (id == null) return;
    final d = (p - _start) / scale;
    final r = _startRect;
    final next = _resizing ? r.resizedBy(d.dx, d.dy) : r.movedBy(d.dx, d.dy);
    widget.onPlace(id, next);
  }

  @override
  Widget build(BuildContext context) {
    final id = _editable;
    final r = id == null ? null : widget.config.device(id).placement;
    return Semantics(
      container: true,
      label: context.strings.lighting.canvasKeyboardHint,
      value: r == null
          ? null
          : '${r.x.round()}, ${r.y.round()} · ${r.w.round()}×${r.h.round()}',
      child: Focus(
        focusNode: _focus,
        onKeyEvent: _onKey,
        onFocusChange: (_) {
          if (mounted) setState(() {});
        },
        child: AspectRatio(
          aspectRatio: canvasWidth / canvasHeight,
          child: LayoutBuilder(
            builder: (context, box) {
              final scale = box.maxWidth / canvasWidth;
              // A pan needs twice the touch slop and the page scroll only
              // once: lower it so a drag started here moves the device.
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  gestureSettings: const DeviceGestureSettings(touchSlop: 8),
                ),
                child: GestureDetector(
                  key: const ValueKey('led-canvas'),
                  behavior: HitTestBehavior.opaque,
                  supportedDevices: _dragDevices,
                  // Report the pointer-down position so the corner resize
                  // handle is tested where the user actually pressed, not
                  // after the pan slop.
                  dragStartBehavior: DragStartBehavior.down,
                  onTapDown: (d) {
                    _focus.requestFocus();
                    widget.onSelect(_hit(d.localPosition, scale));
                  },
                  onPanStart: (d) => _panStart(d.localPosition, scale),
                  onPanUpdate: (d) => _panUpdate(d.localPosition, scale),
                  onPanEnd: (_) => _drag = null,
                  onPanCancel: () => _drag = null,
                  child: Container(
                    foregroundDecoration: BoxDecoration(
                      border: Border.all(
                        color: _focus.hasFocus
                            ? context.colors.accent
                            : Colors.transparent,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CustomPaint(
                        painter: LedCanvasPainter(
                          config: widget.config,
                          selected: widget.selected,
                          time: widget.time,
                          colors: context.colors,
                          frame: widget.frame,
                        ),
                        size: Size.infinite,
                      ),
                    ),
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
