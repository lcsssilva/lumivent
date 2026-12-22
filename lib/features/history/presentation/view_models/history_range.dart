/// How far back the History screen looks. The trend keeps one hour, so the
/// longest range is all of it.
enum HistoryRange {
  fiveMinutes(Duration(minutes: 5)),
  fifteenMinutes(Duration(minutes: 15)),
  oneHour(Duration(hours: 1));

  const HistoryRange(this.duration);
  final Duration duration;
}
