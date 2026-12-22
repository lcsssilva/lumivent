import '../../../core/i18n/app_strings.dart';
import '../../devices/devices.dart';
import '../domain/diagnostics/diagnostic_check.dart';
import 'diagnostics_labels.dart';
import 'view_models/diagnostics_ui_state.dart';

/// Plain-text report of everything the diagnostics page shows, in the
/// language of [strings], ready to paste into a bug report.
String diagnosticsReport(DiagnosticsUiState ui, AppStrings strings) {
  final system = strings.system;
  final devices = strings.devices;
  final out = StringBuffer()
    ..writeln(system.reportTitle)
    ..writeln()
    ..writeln(system.backendTitle)
    ..writeln(
      '${system.dataSource}: '
      '${ui.simulated ? strings.shell.simulatedData : system.realHardware}',
    )
    ..writeln(
      '${system.telemetry}: '
      '${switch (ui.telemetry) {
        TelemetryState.waiting => system.telemetryWaiting,
        TelemetryState.live => system.telemetryLive,
        TelemetryState.stale => system.telemetryStale,
      }}',
    )
    ..writeln()
    ..writeln(devices.devices);
  final snapshot = ui.devices;
  if (snapshot == null) {
    out.writeln(devices.detectingDevices);
  } else {
    if (snapshot.conflicts.isNotEmpty) {
      out.writeln(
        devices.conflicts(
          snapshot.conflicts.join(devices.joinedBy),
          plural: snapshot.conflicts.length > 1,
        ),
      );
    }
    for (final device in snapshot.devices) {
      final detail = device.detail;
      final issue = deviceIssue(device, strings);
      out.write(
        '- ${deviceName(device, strings)} (${device.model}): '
        '${device.status.label(strings, lost: ui.lostDevices.contains(device.id))}',
      );
      if (issue != null) out.write(' - $issue');
      if (detail != null) out.write(' [$detail]');
      out.writeln();
    }
  }
  _writeChecks(
    out,
    system.permissionsAndDrivers,
    ui.environmentChecks,
    strings,
    emptyText: ui.checkingEnvironment ? system.checking : system.checksFailed,
  );
  _writeChecks(out, system.engineChecks, ui.engineChecks, strings);
  return out.toString();
}

void _writeChecks(
  StringBuffer out,
  String title,
  List<DiagnosticCheck> checks,
  AppStrings strings, {
  String? emptyText,
}) {
  out
    ..writeln()
    ..writeln(title);
  if (checks.isEmpty && emptyText != null) out.writeln(emptyText);
  for (final check in checks) {
    final detail = diagnosticDetail(check, strings);
    out.writeln(
      '- [${check.state.name}] '
      '${diagnosticLabel(check.id, strings.system)}'
      '${detail.isEmpty ? '' : ': $detail'}',
    );
  }
}
