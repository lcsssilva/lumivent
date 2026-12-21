part of 'shell_view.dart';

class _ShellViewState extends ConsumerState<ShellView> {
  @override
  Widget build(BuildContext context) {
    // One notification per failed write: the provider emits a new event for
    // consecutive failures, and provider notifications reach the listener
    // without waiting for an unrelated frame or being dropped when a later
    // write succeeds first.
    ref.listen(configWriteFailuresProvider, (_, event) {
      if (event.value == null || !mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.strings.common.configWriteFailed)),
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
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Sidebar(
            route: route,
            devices: ui.devices,
            lostDevices: ui.lostDevices,
            activeAlerts: ui.activeAlerts,
            onRoute: viewModel.go,
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TopBar(
                  route: route,
                  latestSensors: ui.latestSensors,
                  sensorsStale: ui.sensorsStale,
                  temperatureUnit: ui.temperatureUnit,
                  argbOff: ui.argbOff,
                  simulated: ui.simulated,
                  onRoute: viewModel.go,
                  onArgbOff: viewModel.setArgbOff,
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
