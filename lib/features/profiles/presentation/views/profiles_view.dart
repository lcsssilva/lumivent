import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/empty_state.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_card.dart';
import '../../../../core/ui/we_sizes.dart';
import '../../application/profile.dart';
import '../../domain/profile_issue.dart';
import '../../domain/profile_name.dart';
import '../profiles_labels.dart';
import '../view_models/profiles_view_model.dart';
import '../widgets/profile_confirm_dialog.dart';
import '../widgets/profile_name_dialog.dart';
import '../widgets/profile_tile.dart';

/// Saved profiles: save the current fan and lighting settings under a name,
/// apply, update, rename, or delete one. Applying, updating, and deleting ask
/// for confirmation first.
class ProfilesView extends ConsumerWidget {
  const ProfilesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final ui = ref.watch(profilesViewModelProvider);
    final viewModel = ref.read(profilesViewModelProvider.notifier);

    // Queued, never replacing the current one: that may be the shell's notice
    // of a failed write.
    void tell(String message) =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));

    Future<bool> confirm(ProfileConfirmDialog dialog) async =>
        await showDialog<bool>(context: context, builder: (_) => dialog) ??
        false;

    Future<void> save() async {
      final name = await showDialog<String>(
        context: context,
        builder: (_) => ProfileNameDialog(
          title: strings.profiles.saveDialogTitle,
          check: (name) => viewModel.checkName(name),
        ),
      );
      if (name == null) return;
      if (viewModel.saveCurrent(name) != null) return;
      if (await viewModel.written && context.mounted) {
        tell(strings.profiles.saved(name));
      }
    }

    Future<void> rename(Profile profile) async {
      final name = await showDialog<String>(
        context: context,
        builder: (_) => ProfileNameDialog(
          title: strings.profiles.renameDialogTitle,
          initialName: profile.name,
          check: (name) => viewModel.checkName(name, renaming: profile.id),
        ),
      );
      if (name != null) viewModel.rename(profile.id, name);
    }

    Future<void> apply(Profile profile) async {
      final ok = await confirm(
        ProfileConfirmDialog(
          title: strings.profiles.applyTitle(profile.name),
          body: strings.profiles.applyBody,
          bullets: [
            strings.profiles.applyChangesFans,
            strings.profiles.applyChangesLighting,
          ],
          note: strings.profiles.applyKeeps,
          confirmLabel: strings.profiles.apply,
        ),
      );
      if (!ok) return;
      final replaced = await viewModel.apply(profile.id);
      if (!context.mounted) return;
      tell(
        replaced
            ? strings.profiles.appliedWithDefaultEffect(profile.name)
            : strings.profiles.applied(profile.name),
      );
    }

    Future<void> update(Profile profile) async {
      final ok = await confirm(
        ProfileConfirmDialog(
          title: strings.profiles.updateTitle(profile.name),
          body: strings.profiles.updateBody,
          confirmLabel: strings.profiles.update,
        ),
      );
      if (ok) viewModel.updateFromCurrent(profile.id);
    }

    Future<void> delete(Profile profile) async {
      final ok = await confirm(
        ProfileConfirmDialog(
          title: strings.profiles.deleteTitle(profile.name),
          body: strings.profiles.deleteBody,
          confirmLabel: strings.profiles.delete,
        ),
      );
      if (ok) viewModel.delete(profile.id);
    }

    return ListView(
      padding: const EdgeInsets.all(WeSizes.unit * 2),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: WeCard(
              title: strings.profiles.savedTitle,
              trailing: Text(
                strings.profiles.count(ui.profiles.length, maxProfiles),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.colors.muted),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.profiles.intro,
                    style: TextStyle(color: context.colors.muted),
                  ),
                  const SizedBox(height: WeSizes.unit * 2),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: WeSizes.unit * 1.5,
                      runSpacing: WeSizes.unit,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: ui.full ? null : save,
                          icon: const Icon(Icons.bookmark_add_outlined),
                          label: Text(strings.profiles.saveCurrent),
                        ),
                        if (ui.full)
                          Text(
                            profileIssueLabel(
                              ProfileIssue.limitReached,
                              strings,
                            ),
                            style: TextStyle(color: context.colors.warn),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: WeSizes.unit),
                  if (ui.isEmpty)
                    EmptyState(
                      icon: Icons.bookmarks_outlined,
                      title: strings.profiles.emptyTitle,
                      body: strings.profiles.emptyBody,
                    )
                  else
                    for (final profile in ui.profiles) ...[
                      const Divider(height: 1),
                      ProfileTile(
                        key: ValueKey(profile.id),
                        name: profile.name,
                        savedAt: profile.savedAt,
                        matches: ui.matches(profile),
                        onApply: () => apply(profile),
                        onUpdate: () => update(profile),
                        onRename: () => rename(profile),
                        onDelete: () => delete(profile),
                      ),
                    ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
