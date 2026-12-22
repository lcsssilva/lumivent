import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/status_tone.dart';
import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';

/// Shown when the address names no component. It offers the way back instead
/// of redirecting, so a bad link never loops.
class HardwareNotFound extends StatelessWidget {
  const HardwareNotFound({super.key, required this.slug, required this.onBack});

  final String slug;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final s = context.strings.hardware;
    return WeCard(
      title: s.notFoundTitle,
      trailing: Icon(
        StatusTone.neutral.icon,
        size: WeSizes.iconLarge,
        color: StatusTone.neutral.color(context.colors),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.notFoundBody(slug),
            style: TextStyle(color: context.colors.muted),
          ),
          const SizedBox(height: WeSizes.unit * 1.5),
          OutlinedButton.icon(
            icon: const Icon(Icons.arrow_back, size: WeSizes.iconMedium),
            label: Text(s.back),
            onPressed: onBack,
          ),
        ],
      ),
    );
  }
}
