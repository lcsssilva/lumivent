/// A mutable clock for provider and notifier tests.
class FakeAlertClock {
  FakeAlertClock([DateTime? start]) : t = start ?? DateTime(2026, 1, 1, 12);

  DateTime t;

  DateTime now() => t;

  void advance(Duration duration) => t = t.add(duration);
}
