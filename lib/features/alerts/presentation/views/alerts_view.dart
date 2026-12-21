import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/we_sizes.dart';
import '../../domain/alert_area.dart';
import '../view_models/alerts_view_model.dart';
import '../widgets/active_alerts_card.dart';
import '../widgets/alert_history_card.dart';
import '../widgets/alerts_off_notice.dart';
import '../widgets/alerts_settings_card.dart';

/// Active alerts, the history of this session, and the alert settings. An
/// alert opens the screen that explains it through [onOpen].
class AlertsView extends ConsumerWidget {
  const AlertsView({super.key, required this.onOpen});

  /// An alert asked to open its screen; the app maps the area to a route.
  final ValueChanged<AlertArea> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(alertsViewModelProvider);
    final viewModel = ref.read(alertsViewModelProvider.notifier);
    const gap = SizedBox(height: WeSizes.unit * 2);
    return ListView(
      padding: const EdgeInsets.all(WeSizes.unit * 3),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (ui.off) ...[const AlertsOffNotice(), gap],
                ActiveAlertsCard(
                  alerts: ui.active,
                  unit: ui.unit,
                  onOpen: onOpen,
                ),
                gap,
                AlertHistoryCard(history: ui.history, unit: ui.unit),
                gap,
                AlertsSettingsCard(
                  config: ui.config,
                  unit: ui.unit,
                  onEnabled: viewModel.setEnabled,
                  onNotifications: viewModel.setNotifications,
                  onThresholdEnabled: viewModel.setThresholdEnabled,
                  onThresholdStep: viewModel.stepThreshold,
                  onFanAlerts: viewModel.setFanAlerts,
                  onDeviceAlerts: viewModel.setDeviceAlerts,
                  onSsdHealthAlerts: viewModel.setSsdHealthAlerts,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
