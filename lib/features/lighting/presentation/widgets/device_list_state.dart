part of 'device_list.dart';

class _DeviceListState extends State<DeviceList> {
  static const _gap = 8.0;
  static const _itemWidth = 220.0;
  static const _scrollbarRoom = 10.0;

  final _scroll = ScrollController();
  bool _canBack = false;
  bool _canNext = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_sync);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(covariant DeviceList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final id = widget.ui.selectedDevice;
    if (id != null && id != oldWidget.ui.selectedDevice) _reveal(id);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Brings the selected item into view, e.g. when it was picked on the canvas.
  void _reveal(LightDeviceId id) {
    if (!_scroll.hasClients) return;
    final i = widget.ui.devices.indexOf(id);
    if (i < 0) return;
    final position = _scroll.position;
    final start = i * (_itemWidth + _gap);
    final end = start + _itemWidth;
    final double target;
    if (start < position.pixels) {
      target = start;
    } else if (end > position.pixels + position.viewportDimension) {
      target = end - position.viewportDimension;
    } else {
      return;
    }
    _scroll.animateTo(
      target.clamp(0.0, position.maxScrollExtent),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  void _sync() {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    final back = position.pixels > .5;
    final next = position.pixels < position.maxScrollExtent - .5;
    if (back == _canBack && next == _canNext) return;
    setState(() {
      _canBack = back;
      _canNext = next;
    });
  }

  void _page(int direction) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final step = (_itemWidth + _gap) * 3;
    final target = (position.pixels + direction * step).clamp(
      0.0,
      position.maxScrollExtent,
    );
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ui = widget.ui;
    final ids = ui.devices;
    final autoHardware = ui.autoHardware;
    final strings = context.strings;
    final l = strings.lighting;

    Widget arrow(IconData icon, String tooltip, bool enabled, int direction) =>
        IconButton(
          key: ValueKey(direction < 0 ? 'devices-prev' : 'devices-next'),
          tooltip: tooltip,
          onPressed: enabled ? () => _page(direction) : null,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(
            width: WeSizes.unit * 3.5,
            height: WeSizes.unit * 3.5,
          ),
          style: const ButtonStyle(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: Icon(icon, size: WeSizes.iconLarge),
        );

    // Own header: the card title row would add a taller gap above the items.
    final header = Row(
      children: [
        Expanded(
          child: Text(
            l.devices,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        arrow(Icons.chevron_left, l.previousDevices, _canBack, -1),
        arrow(Icons.chevron_right, l.nextDevices, _canNext, 1),
      ],
    );

    final strip = ScrollConfiguration(
      // The carousel must also follow a mouse drag on desktop.
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
        scrollbars: false,
      ),
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) {
          _sync();
          return false;
        },
        child: Scrollbar(
          controller: _scroll,
          thumbVisibility: true,
          thickness: 4,
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: _scrollbarRoom),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, id) in ids.indexed) ...[
                  if (i > 0) const SizedBox(width: _gap),
                  SizedBox(
                    width: _itemWidth,
                    child: DeviceItem(
                      id: id,
                      deviceConfig: ui.config.device(id),
                      status: ui.deviceStatus(id),
                      phase: ui.outputPhase(id),
                      turnedOff: ui.isTurnedOff(id),
                      auto: autoHardware.contains(id),
                      fanGroupNames: ui.fanGroupNames,
                      selected: ui.selectedDevice == id,
                      onTap: () => widget.onSelect(id),
                      onEdit: widget.onEdit,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return WeCard(
      padding: const EdgeInsets.fromLTRB(
        WeSizes.unit * 2,
        WeSizes.unit,
        WeSizes.unit * 2,
        WeSizes.unit,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          const SizedBox(height: WeSizes.unit / 2),
          strip,
        ],
      ),
    );
  }
}
