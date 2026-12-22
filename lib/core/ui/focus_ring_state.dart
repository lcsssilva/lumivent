part of 'focus_ring.dart';

class _FocusRingState extends State<FocusRing> {
  late final _node = FocusNode()..addListener(_focusChanged);
  bool _visible = false;

  // The outline marks keyboard focus only: the pointer does not need a ring.
  void _focusChanged() {
    final visible =
        _node.hasPrimaryFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (visible != _visible) setState(() => _visible = visible);
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      borderRadius: widget.radius,
      border: _visible
          ? Border.all(color: widget.color ?? context.colors.accent, width: 2)
          : null,
    ),
    child: widget.builder(_node),
  );
}
