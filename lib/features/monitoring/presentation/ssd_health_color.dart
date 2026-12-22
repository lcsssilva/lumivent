import 'package:material_ui/material_ui.dart';

import '../../../core/ui/lumivent_colors.dart';
import '../../../core/ui/status_tone.dart';
import '../domain/ssd.dart';

StatusTone ssdHealthTone(SsdHealth health) => switch (health) {
  SsdHealth.good => StatusTone.ok,
  SsdHealth.caution => StatusTone.warn,
  SsdHealth.bad => StatusTone.danger,
};

Color ssdHealthColor(SsdHealth health, LumiventColors colors) =>
    ssdHealthTone(health).color(colors);
