// Severity presentation: an icon, a word, and a semantic color together, so
// the level never depends on color alone.

import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/ui/lumivent_colors.dart';
import '../../../core/ui/status_tone.dart';
import '../domain/alert_severity.dart';

StatusTone severityTone(AlertSeverity severity) => switch (severity) {
  AlertSeverity.critical => StatusTone.danger,
  AlertSeverity.warning => StatusTone.warn,
};

IconData severityIcon(AlertSeverity severity) => severityTone(severity).icon;

Color severityColor(AlertSeverity severity, LumiventColors colors) =>
    severityTone(severity).color(colors);

String severityLabel(AlertSeverity severity, AppStrings strings) =>
    switch (severity) {
      AlertSeverity.critical => strings.alerts.severityCritical,
      AlertSeverity.warning => strings.alerts.severityWarning,
    };
