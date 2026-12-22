/// Whether the current configuration reached a device that is ready.
///
/// This is the engine's own bookkeeping, never a read-back: no Lumivent driver
/// asks a lighting device what it shows, so there is no "confirmed" value.
enum LightOutputDelivery {
  /// The current configuration has not had an accepted write on the device
  /// yet (also the value of a device that is not ready, where it means
  /// nothing).
  pending,

  /// A write composed from the current configuration was accepted by the
  /// operating system or driver (a hidraw write, an I²C/SMBus transfer), or
  /// the device already showed that output. The device did not confirm it.
  sent,
}
