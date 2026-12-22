import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../devices/devices.dart' show DevicesCard;
import '../diagnostics_report.dart';
import '../view_models/diagnostics_view_model.dart';
import '../widgets/backend_card.dart';
import '../widgets/diagnostics_card.dart';

/// Diagnostics page: backend mode and telemetry, detected devices, and the
/// environment and engine checks, with a button that copies them as text.
class DiagnosticsView extends ConsumerWidget {
  const DiagnosticsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(diagnosticsViewModelProvider);
    final viewModel = ref.read(diagnosticsViewModelProvider.notifier);
    final strings = context.strings;
    const gap = SizedBox(height: WeSizes.unit * 2);
    return ListView(
      padding: const EdgeInsets.all(WeSizes.unit * 2),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BackendCard(
                  simulated: ui.simulated,
                  telemetry: ui.telemetry,
                  onCopyReport: () async {
                    final messenger = ScaffoldMessenger.maybeOf(context);
                    await Clipboard.setData(
                      ClipboardData(text: diagnosticsReport(ui, strings)),
                    );
                    messenger?.showSnackBar(
                      SnackBar(content: Text(strings.system.reportCopied)),
                    );
                  },
                ),
                gap,
                DevicesCard(
                  snapshot: ui.devices,
                  lostDevices: ui.lostDevices,
                  onRescan: viewModel.rescanDevices,
                ),
                gap,
                DiagnosticsCard(
                  title: strings.system.permissionsAndDrivers,
                  checks: ui.environmentChecks,
                  emptyText: ui.checkingEnvironment
                      ? strings.system.checking
                      : strings.system.checksFailed,
                ),
                gap,
                DiagnosticsCard(
                  title: strings.system.engineChecks,
                  checks: ui.engineChecks,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
