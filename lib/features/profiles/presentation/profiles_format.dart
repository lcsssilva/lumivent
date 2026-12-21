// Date formatting of the Profiles screen.

String _two(int n) => n.toString().padLeft(2, '0');

/// `yyyy-MM-dd HH:mm` in local time; the same in every language.
String formatSavedAt(DateTime at) {
  final local = at.toLocal();
  return '${local.year}-${_two(local.month)}-${_two(local.day)} '
      '${_two(local.hour)}:${_two(local.minute)}';
}
