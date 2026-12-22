// Environment checks (phase 0) shown in Settings. They run on the UI isolate,
// so every file and process access is asynchronous and bounded.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import '../../../core/platform/smbus.dart';
import '../../devices/devices_infrastructure.dart' show furyBusName;
import '../../monitoring/monitoring_infrastructure.dart'
    show findNvmeSmartHelper;
import '../domain/diagnostics/diagnostics.dart';
import '../domain/diagnostics/udev_rules_data.dart';
import '../domain/diagnostics/board_sensors_data.dart';
import '../domain/diagnostics/memory_smbus_data.dart';
import '../domain/diagnostics/memory_temperature_data.dart';
import '../domain/diagnostics/nvme_helper_data.dart';
import '../domain/diagnostics/diagnostic_check.dart';
import '../domain/diagnostics/environment_diagnostics.dart';

/// Longest `getcap` may take.
const getcapTimeout = Duration(seconds: 2);

/// Longest the whole run may take.
const diagnosticsTimeout = Duration(seconds: 5);

class LinuxDiagnostics implements EnvironmentDiagnostics {
  const LinuxDiagnostics();

  @override
  Future<List<DiagnosticCheck>> run() =>
      runDiagnostics().timeout(diagnosticsTimeout);
}

/// Names of the hwmon chips present (`/sys/class/hwmon/*/name`). A chip that
/// goes away while being read is left out.
Future<Set<String>> hwmonNames({
  String sysfsRoot = '/sys',
  Future<String> Function(File file)? read,
}) async {
  final dir = Directory('$sysfsRoot/class/hwmon');
  final names = <String>{};
  try {
    await for (final e in dir.list()) {
      final file = File('${e.path}/name');
      try {
        names.add((await (read?.call(file) ?? file.readAsString())).trim());
      } on FileSystemException {
        // No name, or unplugged between the listing and the read.
      }
    }
  } on FileSystemException {
    // No hwmon class at all.
  }
  return names;
}

/// Is the SMART helper installed with `cap_sys_admin`? Pending when `getcap`
/// does not answer within [timeout].
Future<DiagnosticCheck> nvmeHelperCheck({
  String? helper,
  Future<String> Function(String path)? getcap,
  Duration timeout = getcapTimeout,
}) async {
  if (helper == null) {
    return const DiagnosticCheck(
      DiagnosticId.nvmeHelper,
      CheckState.warn,
      NvmeHelperData(hasCaps: false),
    );
  }
  final String caps;
  try {
    caps = await (getcap?.call(helper) ?? _getcap(helper)).timeout(timeout);
  } on TimeoutException {
    return DiagnosticCheck(
      DiagnosticId.nvmeHelper,
      CheckState.pending,
      NvmeHelperData(path: helper, hasCaps: false),
    );
  }
  final hasCaps = caps.contains('cap_sys_admin');
  return DiagnosticCheck(
    DiagnosticId.nvmeHelper,
    hasCaps ? CheckState.ok : CheckState.warn,
    NvmeHelperData(path: helper, hasCaps: hasCaps),
  );
}

/// Output of `getcap`, which is killed if it outlives [getcapTimeout].
Future<String> _getcap(String path) async {
  final Process process;
  try {
    process = await Process.start('getcap', [path]);
  } on ProcessException {
    return '';
  }
  final killer = Timer(getcapTimeout, process.kill);
  unawaited(process.stderr.drain<void>());
  try {
    return await process.stdout.transform(utf8.decoder).join();
  } finally {
    killer.cancel();
  }
}

/// Is the udev rule installed by the package (`/usr/lib/udev/rules.d`) or by
/// the legacy manual setup (`/etc/udev/rules.d`)?
Future<bool> udevRulesInstalled({
  String etcRoot = '/etc',
  String usrRoot = '/usr',
}) async {
  const name = udevRulesFileName;
  return await File('$etcRoot/udev/rules.d/$name').exists() ||
      await File('$usrRoot/lib/udev/rules.d/$name').exists();
}

Future<List<DiagnosticCheck>> runDiagnostics({
  String sysfsRoot = '/sys',
  String etcRoot = '/etc',
  String usrRoot = '/usr',
  Future<DiagnosticCheck> Function()? nvmeHelper,
}) async {
  final hwmon = await hwmonNames(sysfsRoot: sysfsRoot);
  final udev = await udevRulesInstalled(etcRoot: etcRoot, usrRoot: usrRoot);
  final bus = await _memoryBus(sysfsRoot);
  final superIo = ['it8689', 'it8792'].where(hwmon.contains).toList();
  final spd = hwmon.contains('spd5118');
  return [
    DiagnosticCheck(
      DiagnosticId.udevRules,
      udev ? CheckState.ok : CheckState.warn,
      UdevRulesData(installed: udev),
    ),
    DiagnosticCheck(
      DiagnosticId.boardSensors,
      superIo.isNotEmpty ? CheckState.ok : CheckState.warn,
      BoardSensorsData(superIo),
    ),
    DiagnosticCheck(
      DiagnosticId.memorySmbus,
      bus != null ? CheckState.ok : CheckState.warn,
      MemorySmbusData(bus: bus),
    ),
    DiagnosticCheck(
      DiagnosticId.memoryTemperature,
      spd ? CheckState.ok : CheckState.warn,
      MemoryTemperatureData(driver: spd ? 'spd5118' : null),
    ),
    await (nvmeHelper ??
        () => nvmeHelperCheck(helper: findNvmeSmartHelper()))(),
  ];
}

/// The synchronous bus search of the transport layer, run off the UI isolate.
/// A bus that disappears during it counts as absent.
Future<String?> _memoryBus(String sysfsRoot) async {
  try {
    return await Isolate.run(
      () => findI2cBusByName(furyBusName, sysfsRoot: sysfsRoot),
    );
  } on FileSystemException {
    return null;
  }
}
