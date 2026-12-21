// Severity presentation: an icon, a word, and a semantic color together, so
// the level never depends on color alone.

import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/ui/lumivent_colors.dart';
import '../domain/alert_severity.dart';

IconData severityIcon(AlertSeverity severity) => switch (severity) {
  AlertSeverity.critical => Icons.error_outline,
  AlertSeverity.warning => Icons.warning_amber_rounded,
};

Color severityColor(AlertSeverity severity, LumiventColors colors) =>
    switch (severity) {
      AlertSeverity.critical => colors.danger,
      AlertSeverity.warning => colors.warn,
    };

String severityLabel(AlertSeverity severity, AppStrings strings) =>
    switch (severity) {
      AlertSeverity.critical => strings.alerts.severityCritical,
      AlertSeverity.warning => strings.alerts.severityWarning,
    };
