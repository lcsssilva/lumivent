/// What the lighting screen says about one device's output, from the engine
/// status. Preview and configuration are not here: the canvas always draws the
/// preview and the panels always edit the saved configuration.
///
/// There is no "confirmed" phase: no lighting device reports what it shows, so
/// the best a device reaches is [sent].
enum DeviceOutputPhase {
  /// The engine has not reported this device yet.
  waiting,

  /// No driver for this device.
  unsupported,

  /// Absent, without permission, or blocked by a guard.
  unavailable,

  /// Ready, but the current configuration has not been accepted yet.
  pending,

  /// The system accepted a write of the current configuration.
  sent,
}
