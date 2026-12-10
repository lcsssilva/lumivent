import 'package:material_ui/material_ui.dart';

import '../../../core/ui/lumivent_colors.dart';
import '../domain/ssd.dart';

Color ssdHealthColor(SsdHealth health, LumiventColors colors) =>
    switch (health) {
      SsdHealth.good => colors.ok,
      SsdHealth.caution => colors.warn,
      SsdHealth.bad => colors.danger,
    };
