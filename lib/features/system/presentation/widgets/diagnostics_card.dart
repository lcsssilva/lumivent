import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_tone.dart';
import '../../../../core/ui/we_card.dart';
import '../diagnostics_labels.dart';
import '../../domain/diagnostics/diagnostics.dart';
import '../../domain/diagnostics/diagnostic_check.dart';
import '../../../../core/ui/we_sizes.dart';

class DiagnosticsCard extends StatelessWidget {
  const DiagnosticsCard({
    super.key,
    required this.title,
    required this.checks,
    this.emptyText,
  });

  final String title;

  /// Checks listed in the card.
  final List<DiagnosticCheck> checks;

  /// Shown instead of the list while there is nothing to list.
  final String? emptyText;

  static StatusTone _tone(CheckState state) => switch (state) {
    CheckState.ok => StatusTone.ok,
    CheckState.warn => StatusTone.warn,
    CheckState.pending => StatusTone.neutral,
  };

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return WeCard(
      title: title,
      child: Column(
        children: [
          if (checks.isEmpty && emptyText != null) Text(emptyText!),
          for (final c in checks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: WeSizes.unit / 2),
              child: Row(
                children: [
                  Icon(
                    c.state == CheckState.pending
                        ? Icons.schedule
                        : _tone(c.state).icon,
                    size: WeSizes.iconMedium,
                    color: _tone(c.state).color(context.colors),
                  ),
                  const SizedBox(width: WeSizes.unit * 1.5),
                  SizedBox(
                    width: 220,
                    child: Text(diagnosticLabel(c.id, strings.system)),
                  ),
                  Expanded(
                    child: Text(
                      diagnosticDetail(c, strings),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.colors.muted),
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
