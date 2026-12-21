import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app_route.dart';

/// Keyboard shortcuts that open a destination, defined once: the shell binds
/// them and the sidebar tooltips print them.
///
/// Ctrl+1 … Ctrl+9 open the first nine destinations in sidebar order; Ctrl+,
/// opens Settings (the GNOME and KDE preferences convention).
const _digitKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
];

/// The destinations reached by Ctrl+1 … Ctrl+9, in order.
final List<AppRoute> numberedRoutes = [
  for (final route in AppRoute.values)
    if (route != AppRoute.settings) route,
].take(_digitKeys.length).toList(growable: false);

/// The shortcut that opens [route], or `null` when it has none.
SingleActivator? shortcutOf(AppRoute route) {
  if (route == AppRoute.settings) {
    return const SingleActivator(LogicalKeyboardKey.comma, control: true);
  }
  final index = numberedRoutes.indexOf(route);
  return index < 0 ? null : SingleActivator(_digitKeys[index], control: true);
}

/// The shortcut of [route] as text (`Ctrl+1`), or `null` when it has none.
/// "Ctrl" is the same in every language.
String? shortcutLabelOf(AppRoute route) {
  final activator = shortcutOf(route);
  if (activator == null) return null;
  return 'Ctrl+${activator.trigger.keyLabel}';
}

/// Every route shortcut, keyed by its activator.
Map<SingleActivator, AppRoute> get routeShortcuts => {
  for (final route in AppRoute.values) ?shortcutOf(route): route,
};

/// Goes back from a detail page to its list.
const backActivator = SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true);
