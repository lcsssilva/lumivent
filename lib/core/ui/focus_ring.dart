import 'package:material_ui/material_ui.dart';

import 'lumivent_colors.dart';

part 'focus_ring_state.dart';

/// A 2 px outline around a clickable surface (`InkWell`, dropdown) while it
/// has keyboard focus. It is painted over the child, so nothing moves.
///
/// [builder] receives the focus node to give to the control: focus of a
/// control nested inside it (a switch on a card) does not light the outline.
/// Material buttons, chips, and switches get theirs from `buildTheme`.
class FocusRing extends StatefulWidget {
  const FocusRing({
    super.key,
    required this.radius,
    this.color,
    required this.builder,
  });

  final BorderRadius radius;

  /// The accent when `null`; a surface already outlined in the accent (a
  /// selected tile) passes the text color.
  final Color? color;

  final Widget Function(FocusNode node) builder;

  @override
  State<FocusRing> createState() => _FocusRingState();
}
