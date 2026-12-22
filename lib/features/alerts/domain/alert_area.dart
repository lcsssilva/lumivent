/// The part of the machine an alert is about. The UI maps it to the screen
/// that explains the condition; the domain knows no routes.
enum AlertArea {
  cpu,
  gpu,
  memory,
  storage,
  motherboard,
  fanHub,

  /// Fans and pump of the Cooling screen.
  cooling,

  /// The hardware overview (conditions without a single component).
  hardware,
}
