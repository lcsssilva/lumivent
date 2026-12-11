import 'package:material_ui/material_ui.dart';

import '../../../core/ui/lumivent_colors.dart';
import 'view_models/dashboard_tone.dart';

/// The semantic color of [tone]. [normal] replaces the "ok" green where a
/// card's accent reads better (a chart line, a headline).
Color toneColor(DashboardTone tone, LumiventColors colors, {Color? normal}) =>
    switch (tone) {
      DashboardTone.normal => normal ?? colors.ok,
      DashboardTone.warning => colors.warn,
      DashboardTone.danger => colors.danger,
      DashboardTone.muted => colors.muted,
    };
