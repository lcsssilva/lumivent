import 'package:material_ui/material_ui.dart';

import '../../../../core/i18n/app_strings_scope.dart';
import '../../../../core/ui/lumivent_colors.dart';
import '../../../../core/ui/we_sizes.dart';

/// A confirmation: a [body] sentence, an optional list of [bullets], and an
/// optional [note]. Pops `true` on confirm and `false` on cancel.
class ProfileConfirmDialog extends StatelessWidget {
  const ProfileConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    this.bullets = const [],
    this.note,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final List<String> bullets;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return AlertDialog(
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(body),
            for (final bullet in bullets)
              Padding(
                padding: const EdgeInsets.only(top: WeSizes.unit),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(bullet)),
                  ],
                ),
              ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(top: WeSizes.unit * 1.5),
                child: Text(
                  note!,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.colors.muted),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(strings.common.cancel),
        ),
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
