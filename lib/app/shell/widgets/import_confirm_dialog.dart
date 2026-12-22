import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings_scope.dart';

/// Asks before an import replaces the configuration. Pops `true` on confirm.
class ImportConfirmDialog extends StatelessWidget {
  const ImportConfirmDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return AlertDialog(
      title: Text(strings.shell.importConfirmTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Text(strings.shell.importConfirmBody),
      ),
      actions: [
        TextButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(strings.common.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(strings.shell.importConfirmAction),
        ),
      ],
    );
  }
}
