/// Version of the local backend contract.
///
/// The current backend runs in the engine isolate. A future Rust backend must
/// speak the same contract over IPC; [version] is exchanged during the
/// handshake so both sides can refuse an incompatible peer instead of
/// misreading commands or telemetry.
abstract final class BackendContract {
  static const name = 'lumivent.backend';

  /// Incremented on incompatible changes to command, event, or reading shapes.
  static const version = 1;
}
