/// Why a backend command failed.
enum CommandError {
  /// The device or the backend does not implement the command.
  unsupported,

  /// The command was understood but refused (range, guard, model check).
  rejected,

  /// The device is not connected or not responding.
  unavailable,

  /// The backend did not answer in time.
  timeout,

  /// The arguments are invalid (missing device, out-of-range value).
  invalidArgument,

  /// The user lacks access to the device (udev rule, capabilities).
  permissionDenied,

  /// The connection to the backend was lost.
  disconnected,

  /// Any other failure; [CommandResult.detail] carries the technical cause.
  internal,
}

/// Outcome of one backend command. A failed command is never reported as
/// success, and [detail] is technical data, not translated text.
class CommandResult {
  const CommandResult.ok(this.command, {this.detail})
    : error = null,
      message = null;

  const CommandResult.failure(
    this.command,
    this.error, {
    this.message,
    this.detail,
  });

  /// Command name (`setLightingConfig`, `setFansConfig`).
  final String command;
  final CommandError? error;

  /// Short technical message from the backend (stable enough to log).
  final String? message;
  final String? detail;

  bool get isOk => error == null;

  CommandResult withDetail(String detail) => error == null
      ? CommandResult.ok(command, detail: detail)
      : CommandResult.failure(command, error, message: message, detail: detail);
}
