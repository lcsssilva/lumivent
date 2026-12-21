part of 'profile_name_dialog.dart';

class _ProfileNameDialogState extends State<ProfileNameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);

  /// The empty-name message waits for the first edit, so the dialog does not
  /// open with an error.
  var _touched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ProfileIssue? get _issue => widget.check(_controller.text);

  void _submit() {
    if (_issue != null) return;
    Navigator.of(context).pop(normalizeProfileName(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final issue = _issue;
    final showIssue =
        issue != null && (_touched || issue != ProfileIssue.empty);
    return AlertDialog(
      title: Text(widget.title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: TextField(
          controller: _controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: strings.profiles.nameLabel,
            errorText: showIssue ? profileIssueLabel(issue, strings) : null,
            counterText: strings.profiles.nameCounter(
              normalizeProfileName(_controller.text).length,
              maxProfileNameLength,
            ),
          ),
          onChanged: (_) => setState(() => _touched = true),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.common.cancel),
        ),
        FilledButton(
          onPressed: issue == null ? _submit : null,
          child: Text(strings.common.save),
        ),
      ],
    );
  }
}
