import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../diagnostics_labels.dart';
import '../../domain/diagnostics/diagnostics.dart';
import '../../domain/diagnostics/diagnostic_check.dart';

class DiagnosticsCard extends StatelessWidget {
  const DiagnosticsCard({super.key, required this.title, required this.checks});

  final String title;

  /// Checks listed in the card.
  final List<DiagnosticCheck> checks;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return WeCard(
      title: title,
      child: Column(
        children: [
          for (final c in checks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    switch (c.state) {
                      CheckState.ok => Icons.check_circle_outline,
                      CheckState.warn => Icons.error_outline,
                      CheckState.pending => Icons.schedule,
                    },
                    size: 18,
                    color: switch (c.state) {
                      CheckState.ok => context.colors.ok,
                      CheckState.warn => context.colors.warn,
                      CheckState.pending => context.colors.muted,
                    },
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 220,
                    child: Text(diagnosticLabel(c.id, strings.system)),
                  ),
                  Expanded(
                    child: Text(
                      diagnosticDetail(c, strings),
                      style: TextStyle(
                        color: context.colors.muted,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
