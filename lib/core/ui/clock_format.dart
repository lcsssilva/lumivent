/// `HH:mm:ss` in 24-hour time; the same in every language.
String formatClock(DateTime at) => [
  at.hour,
  at.minute,
  at.second,
].map((value) => '$value'.padLeft(2, '0')).join(':');
