/// What one reading says about a condition.
enum AlertCondition {
  /// The condition holds.
  violating,

  /// The condition is over (below the threshold minus the hysteresis, fan
  /// turning, device back).
  recovered,

  /// Neither: inside the hysteresis band, or a fan that never turned. Starts
  /// no alert and clears none.
  neutral,

  /// No usable reading: starts no alert and clears none.
  unknown,
}
