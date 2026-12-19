/// Availability of the sensors of a component, separate from the status of
/// its device (an RGB device can fail while the sensors keep reading).
enum HardwareSensorStatus {
  /// No sample has arrived yet.
  waiting,

  /// Samples arrive, but none of the component's metrics was ever seen.
  noReading,

  /// The component was read, but sampling stopped: the values are old.
  stale,

  /// Read and current.
  live,
}
