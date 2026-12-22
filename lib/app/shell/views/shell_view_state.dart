part of 'shell_view.dart';

class _ShellViewState extends ConsumerState<ShellView> {
  // Holds focus when nothing else has it, so the shortcuts are live from the
  // first frame. Tab skips it.
  final _shellFocus = FocusNode(debugLabel: 'shell', skipTraversal: true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final primary = FocusManager.instance.primaryFocus;
      if (mounted && (primary == null || primary is FocusScopeNode)) {
        _shellFocus.requestFocus();
      }
      _tellRecoveredConfig();
    });
  }

  /// Says once that the configuration file was unreadable and where it went.
  void _tellRecoveredConfig() {
    if (!mounted) return;
    final backup = ref.read(configStoreProvider).takeRecoveredBackup();
    if (backup == null) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 30),
        showCloseIcon: true,
        content: Text(context.strings.common.configRecovered(backup)),
      ),
    );
  }

  @override
  void dispose() {
    _shellFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // One notification per failed write: the provider emits a new event for
    // consecutive failures, and provider notifications reach the listener
    // without waiting for an unrelated frame or being dropped when a later
    // write succeeds first.
    ref.listen(configWriteFailuresProvider, (_, event) {
      final failure = event.value;
      if (failure == null || !mounted) return;
      final common = context.strings.common;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            failure.cause is NewerSectionSchema
                ? common.configNewerSchema
                : common.configWriteFailed,
          ),
        ),
      );
    });
    ref.listen(fanPortsProvider, (_, change) {
      if (change == null || !mounted) return;
      final s = context.strings.shell;
      final from = change.from;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            change.ambiguous
                ? s.fanPortAmbiguous(change.port)
                : from != null
                ? s.fanPortMoved(from, change.port)
                : s.fanPortAdded(change.port),
          ),
        ),
      );
    });
    final ui = ref.watch(shellViewModelProvider);
    final viewModel = ref.read(shellViewModelProvider.notifier);
    final route = AppRoute.fromLocation(GoRouterState.of(context).uri.path);
    final parent = AppRoute.listOf(GoRouterState.of(context).uri.path);
    return CallbackShortcuts(
      // Bound above the page, so a shortcut works wherever focus is in the
      // window. Dialogs are routes above the shell: their focus is outside
      // this subtree, so the shortcuts do not navigate behind a dialog.
      bindings: {
        for (final entry in routeShortcuts.entries)
          entry.key: () => viewModel.go(entry.value),
        if (parent != null) backActivator: () => viewModel.go(parent),
      },
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Focus(
          focusNode: _shellFocus,
          child: Scaffold(body: _body(ui, viewModel, route)),
        ),
      ),
    );
  }

  /// Tab order is explicit, in reading order: the sidebar, the top bar, then
  /// the page content. Reading-order geometry alone would enter the page first
  /// (its focusable cards sit higher than the sidebar's first item), so each
  /// region is a [FocusTraversalGroup] with a numeric order.
  Widget _body(ShellUiState ui, ShellViewModel viewModel, AppRoute route) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FocusTraversalOrder(
          order: const NumericFocusOrder(0),
          child: FocusTraversalGroup(
            child: Sidebar(
              route: route,
              devices: ui.devices,
              lostDevices: ui.lostDevices,
              activeAlerts: ui.activeAlerts,
              onRoute: viewModel.go,
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: FocusTraversalGroup(
                  child: TopBar(
                    route: route,
                    latestSensors: ui.latestSensors,
                    sensorsStale: ui.sensorsStale,
                    temperatureUnit: ui.temperatureUnit,
                    argbOff: ui.argbOff,
                    simulated: ui.simulated,
                    onRoute: viewModel.go,
                    onArgbOff: viewModel.setArgbOff,
                  ),
                ),
              ),
              if (ui.engineLost) const EngineLostBanner(),
              Expanded(
                child: FocusTraversalOrder(
                  order: const NumericFocusOrder(2),
                  child: FocusTraversalGroup(child: widget.child),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
