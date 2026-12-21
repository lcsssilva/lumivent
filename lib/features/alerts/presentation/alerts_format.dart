// Time formatting of the Alerts screen.

String _two(int n) => n.toString().padLeft(2, '0');

/// `HH:mm:ss` in local 24-hour time; the same in every language.
String formatClock(DateTime at) =>
    '${_two(at.hour)}:${_two(at.minute)}:${_two(at.second)}';
