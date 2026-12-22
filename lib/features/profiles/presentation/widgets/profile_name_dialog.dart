import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../domain/profile_issue.dart';
import '../../domain/profile_name.dart';
import '../profiles_labels.dart';

part 'profile_name_dialog_state.dart';

/// Asks for a profile name and checks it while the user types: the message
/// shows under the field and Save stays disabled until the name is valid.
/// Pops the trimmed name on Save and `null` on cancel.
class ProfileNameDialog extends StatefulWidget {
  const ProfileNameDialog({
    super.key,
    required this.title,
    required this.check,
    this.initialName = '',
  });

  final String title;
  final String initialName;

  /// Why a name is not valid, or `null`; provided by the view model.
  final ProfileIssue? Function(String name) check;

  @override
  State<ProfileNameDialog> createState() => _ProfileNameDialogState();
}
