import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';

/// Shown when no profile is saved: says what a profile is and how to save the
/// current settings as one.
class ProfilesEmptyState extends StatelessWidget {
  const ProfilesEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit * 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.bookmarks_outlined, color: context.colors.muted),
          const SizedBox(width: WeSizes.unit * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.profiles.emptyTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.profiles.emptyBody,
                  style: TextStyle(color: context.colors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
