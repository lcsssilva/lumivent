import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings_scope.dart';
import '../../../core/ui/lumivent_colors.dart';
import '../../../core/ui/we_sizes.dart';

/// Stays above the pages once the hardware engine has stopped.
class EngineLostBanner extends StatelessWidget {
  const EngineLostBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.danger;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: WeSizes.unit * 2,
          vertical: WeSizes.unit,
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: color),
            const SizedBox(width: WeSizes.unit * 1.5),
            Expanded(
              child: Text(
                context.strings.shell.engineStopped,
                style: TextStyle(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
