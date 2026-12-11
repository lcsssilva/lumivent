import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_dot.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../preferences/preferences.dart' show TemperatureUnit;
import '../dashboard_tone_color.dart';
import '../view_models/dashboard_cooling_group_ui_state.dart';

/// One hub fan group: name, measured speed, and the duty or safe-speed note.
class DashboardCoolingGroupRow extends StatelessWidget {
  const DashboardCoolingGroupRow({
    super.key,
    required this.group,
    required this.unit,
  });

  final DashboardCoolingGroupUiState group;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final detail = group.detailText(strings);
    final color = toneColor(group.tone, context.colors);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          StatusDot(color, size: 8),
          const SizedBox(width: WeSizes.unit),
          Expanded(
            child: Text(group.label(strings), overflow: TextOverflow.ellipsis),
          ),
          if (detail != null) ...[
            Text(
              detail,
              style: TextStyle(
                color: group.failsafe
                    ? context.colors.warn
                    : context.colors.muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: WeSizes.unit * 1.5),
          ],
          Text(
            group.rpmText(strings, unit),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
