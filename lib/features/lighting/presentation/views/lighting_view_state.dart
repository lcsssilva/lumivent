part of 'lighting_view.dart';

class _LightingViewState extends ConsumerState<LightingView>
    with SingleTickerProviderStateMixin {
  static const _frame = Duration(milliseconds: 33);

  /// Card width from which the global settings share one line.
  static const _oneLineWidth = 1150.0;

  /// The preview is at most this share of the page height, so the library
  /// and the card header stay close; never limited below the minimum.
  static const _canvasHeightShare = .6;
  static const _minCanvasHeight = 200.0;

  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  LightingViewModel get _viewModel =>
      ref.read(lightingViewModelProvider.notifier);

  @override
  void initState() {
    super.initState();
    // createTicker follows TickerMode, so it stops while the page is hidden.
    _ticker = createTicker((elapsed) {
      if (elapsed - _last < _frame) return;
      _last = elapsed;
      _time.value = elapsed.inMicroseconds / 1e6;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  Widget _argbBanner() {
    final l = context.strings.lighting;
    return Container(
      key: const ValueKey('argb-off-banner'),
      padding: const EdgeInsets.symmetric(
        horizontal: WeSizes.unit * 1.5,
        vertical: WeSizes.unit / 2,
      ),
      decoration: BoxDecoration(
        color: context.colors.warn.withValues(alpha: .1),
        border: Border.all(color: context.colors.warn.withValues(alpha: .4)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lightbulb_outline,
            size: WeSizes.iconSmall,
            color: context.colors.warn,
          ),
          const SizedBox(width: WeSizes.unit),
          Expanded(child: Text(l.allArgbOff)),
          TextButton(
            key: const ValueKey('argb-on'),
            onPressed: _viewModel.turnArgbOn,
            child: Text(l.turnOn),
          ),
        ],
      ),
    );
  }

  /// Brightness, suspend, and hardware effects: one line when the card is
  /// wide enough for it at the current text scale, two otherwise.
  Widget _globalCard(LightingConfig cfg, AppStrings strings) {
    final l = strings.lighting;
    const gap = WeSizes.unit * 2;
    final brightness = <Widget>[
      Text(l.brightness, style: const TextStyle(fontWeight: FontWeight.w500)),
      Expanded(
        child: Slider(
          key: const ValueKey('global-brightness'),
          value: cfg.brightness.clamp(0.0, 1.0),
          onChanged: _viewModel.setBrightness,
        ),
      ),
      SizedBox(width: 48, child: Text('${(cfg.brightness * 100).round()} %')),
      const SizedBox(width: gap),
    ];
    final sleep = <Widget>[
      // Long in English; shrinks before the slider does.
      Flexible(
        child: Text(l.offOnSleep, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      const SizedBox(width: WeSizes.unit),
      Switch(
        key: const ValueKey('off-on-sleep'),
        value: cfg.offOnSleep,
        onChanged: _viewModel.setOffOnSleep,
      ),
    ];
    final hardware = <Widget>[
      Tooltip(
        message: l.hardwareEffectsHint,
        child: Icon(
          Icons.info_outline,
          size: WeSizes.iconSmall,
          color: context.colors.muted,
        ),
      ),
      const SizedBox(width: WeSizes.unit),
      Switch(
        key: const ValueKey('auto-hardware'),
        value: cfg.autoHardware,
        onChanged: _viewModel.setAutoHardware,
      ),
    ];
    return WeCard(
      padding: const EdgeInsets.symmetric(
        horizontal: WeSizes.unit * 2.5,
        vertical: WeSizes.unit,
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final oneLine =
              box.maxWidth >=
              MediaQuery.textScalerOf(context).scale(_oneLineWidth);
          if (oneLine) {
            return Row(
              children: [
                ...brightness,
                ...sleep,
                const SizedBox(width: gap),
                Text(l.useHardwareEffects),
                const SizedBox(width: WeSizes.unit),
                ...hardware,
              ],
            );
          }
          return Column(
            children: [
              Row(children: [...brightness, ...sleep]),
              Row(
                children: [
                  Expanded(child: Text(l.useHardwareEffects)),
                  ...hardware,
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  /// The preview takes the width of its column, limited on wide windows to a
  /// share of the [viewportHeight] tall page.
  Widget _canvasCard(
    LightingUiState ui,
    AppStrings strings,
    double viewportHeight,
  ) {
    final cfg = ui.config;
    final installed = ui.installedEffects;
    final selected = ui.selectedDevice;
    final l = strings.lighting;
    const gap = WeSizes.unit * 2;
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.colors.muted);
    final maxCanvasHeight = math.max(
      _minCanvasHeight,
      viewportHeight * _canvasHeightShare,
    );
    return WeCard(
      title: l.previewTitle(canvasWidth, canvasHeight),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Tooltip(
          message: l.previewNote,
          child: Text(
            l.previewNote,
            key: const ValueKey('preview-note'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxCanvasHeight * canvasWidth / canvasHeight,
                    ),
                    child: LedCanvas(
                      config: cfg,
                      time: _time,
                      frame: ui.frames,
                      selected: selected,
                      onSelect: _viewModel.selectDevice,
                      onPlace: _viewModel.placeDevice,
                    ),
                  ),
                ),
                const SizedBox(height: WeSizes.unit / 2),
                Text(l.canvasKeyboardHint, style: muted),
                const SizedBox(height: gap),
                Text(l.effectLibrary, style: muted),
                const SizedBox(height: WeSizes.unit),
                Wrap(
                  spacing: WeSizes.unit,
                  runSpacing: WeSizes.unit,
                  children: [
                    for (final e in nativeEffects)
                      ChoiceChip(
                        key: ValueKey('effect-${e.id}'),
                        label: Text(effectLabel(strings, e.id, e.name)),
                        selected: cfg.effectId == e.id,
                        onSelected: (_) => _viewModel.selectEffect(e.id),
                      ),
                    for (final e in installed)
                      ChoiceChip(
                        key: ValueKey('effect-${e.effectId}'),
                        label: Text(e.title),
                        selected: cfg.effectId == e.effectId,
                        onSelected: e.canRun
                            ? (_) => _viewModel.selectEffect(e.effectId)
                            : null,
                      ),
                  ],
                ),
                if (installed.isEmpty) ...[
                  const SizedBox(height: WeSizes.unit),
                  Text(
                    l.importEffectsHint,
                    key: const Key('no-installed-effects'),
                    style: muted,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: gap),
          SizedBox(
            width: 340,
            child: LightingModePanel(
              ui: ui,
              onEdit: _viewModel.edit,
              onIdentify: _viewModel.identify,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(lightingViewModelProvider);
    final cfg = ui.config;
    const gap = WeSizes.unit * 2;

    return LayoutBuilder(
      builder: (context, page) => SingleChildScrollView(
        key: const ValueKey('lighting-scroll'),
        padding: const EdgeInsets.all(WeSizes.unit * 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cfg.argbOff) ...[_argbBanner(), const SizedBox(height: gap)],
            _globalCard(cfg, context.strings),
            const SizedBox(height: gap),
            DeviceList(
              ui: ui,
              onSelect: _viewModel.selectDevice,
              onEdit: _viewModel.edit,
            ),
            const SizedBox(height: gap),
            _canvasCard(ui, context.strings, page.maxHeight),
          ],
        ),
      ),
    );
  }
}
