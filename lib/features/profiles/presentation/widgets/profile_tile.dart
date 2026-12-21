import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/status_pill.dart';
import '../../../../core/ui/we_sizes.dart';
import '../profiles_format.dart';

/// One saved profile: its name, when it was saved, whether it matches the
/// current settings, and its actions.
class ProfileTile extends StatelessWidget {
  const ProfileTile({
    super.key,
    required this.name,
    required this.savedAt,
    required this.matches,
    required this.onApply,
    required this.onUpdate,
    required this.onRename,
    required this.onDelete,
  });

  final String name;
  final DateTime savedAt;
  final bool matches;
  final VoidCallback onApply;
  final VoidCallback onUpdate;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WeSizes.unit),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: WeSizes.tight),
                Wrap(
                  spacing: WeSizes.unit,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      strings.profiles.savedOn(formatSavedAt(savedAt)),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.muted),
                    ),
                    if (matches)
                      StatusPill(
                        label: strings.profiles.matchesCurrent,
                        color: colors.ok,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: WeSizes.unit),
          Tooltip(
            message: strings.profiles.applyTooltip(name),
            child: FilledButton.tonal(
              onPressed: onApply,
              child: Text(strings.profiles.apply),
            ),
          ),
          IconButton(
            tooltip: strings.profiles.updateTooltip(name),
            icon: const Icon(Icons.save_as_outlined),
            onPressed: onUpdate,
          ),
          IconButton(
            tooltip: strings.profiles.renameTooltip(name),
            icon: const Icon(Icons.edit_outlined),
            onPressed: onRename,
          ),
          IconButton(
            tooltip: strings.profiles.deleteTooltip(name),
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
