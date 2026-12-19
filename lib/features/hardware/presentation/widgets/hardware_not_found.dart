import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';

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
      trailing: Icon(Icons.help_outline, size: 20, color: context.colors.muted),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.notFoundBody(slug),
            style: TextStyle(color: context.colors.muted),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(s.back),
            onPressed: onBack,
          ),
        ],
      ),
    );
  }
}
