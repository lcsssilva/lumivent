import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings_scope.dart';
import '../../../core/ui/error_snack_bar.dart';
import '../../../core/persistence/config_store.dart';
import '../../../core/persistence/newer_section_schema.dart';
import '../../fan_ports/fan_ports_notifier.dart';
import '../../navigation/app_route.dart';
import '../../navigation/route_shortcuts.dart';
import '../view_models/shell_ui_state.dart';
import '../view_models/shell_view_model.dart';
import '../widgets/engine_lost_banner.dart';
import '../widgets/sidebar.dart';
import '../widgets/top_bar.dart';

part 'shell_view_state.dart';

/// Frame around every page: the sidebar, the top bar, and the page the router
/// selected. The router owns the location; the shell only renders it.
class ShellView extends ConsumerStatefulWidget {
  const ShellView({super.key, required this.child});

  /// Page content selected by the router.
  final Widget child;

  @override
  ConsumerState<ShellView> createState() => _ShellViewState();
}
