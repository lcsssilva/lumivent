import 'alert.dart';

/// Timing state of one condition: since when it has been violating (before
/// it fires) or recovered (before it clears), and the alert once it fired.
class AlertTrack {
  DateTime? pendingSince;
  DateTime? clearSince;
  Alert? active;

  bool get isIdle =>
      pendingSince == null && clearSince == null && active == null;
}
