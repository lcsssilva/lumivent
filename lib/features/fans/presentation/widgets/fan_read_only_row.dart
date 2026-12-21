import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../preferences/preferences.dart' show TemperatureUnit;
import '../view_models/read_only_fan_ui_state.dart';

/// One read-only fan: its name and its speed (or why there is none).
class FanReadOnlyRow extends StatelessWidget {
  const FanReadOnlyRow({
    super.key,
    required this.fan,
    required this.unit,
    this.stale = false,
  });

  final ReadOnlyFanUiState fan;
  final TemperatureUnit unit;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit * .5),
      child: Opacity(
        opacity: stale ? .5 : 1,
        child: Row(
          children: [
            Expanded(
              child: Text(
                fan.label(strings),
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.muted),
              ),
            ),
            Text(
              fan.text(strings, unit),
              key: ValueKey('read-only-${fan.metricId}'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: fan.isFault ? colors.warn : colors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
