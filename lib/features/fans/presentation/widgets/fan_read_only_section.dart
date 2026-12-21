import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/no_reading.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../../preferences/preferences.dart' show TemperatureUnit;
import '../view_models/read_only_fan_ui_state.dart';
import 'fan_read_only_row.dart';

/// The pump, motherboard fans, and GPU fan that were seen. Lumivent only
/// reads them; there is no control here.
class FanReadOnlySection extends StatelessWidget {
  const FanReadOnlySection({
    super.key,
    required this.fans,
    required this.unit,
    this.stale = false,
  });

  final List<ReadOnlyFanUiState> fans;
  final TemperatureUnit unit;
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final f = context.strings.fans;
    return WeCard(
      title: f.readOnlyTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            f.readOnlyHint,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.colors.muted),
          ),
          const SizedBox(height: WeSizes.unit),
          if (fans.isEmpty)
            NoReading(f.readOnlyEmpty)
          else
            for (final fan in fans)
              FanReadOnlyRow(fan: fan, unit: unit, stale: stale),
        ],
      ),
    );
  }
}
