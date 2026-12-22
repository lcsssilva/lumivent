import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../devices/devices.dart' show devicesProvider;
import '../domain/diagnostics/diagnostic_check.dart';
import '../domain/diagnostics/environment_diagnostics.dart';

final environmentDiagnosticsProvider = Provider<EnvironmentDiagnostics>(
  (ref) => throw UnimplementedError('environmentDiagnosticsProvider'),
);

/// Environment checks. While a new run is in progress the value is still the
/// previous result.
final diagnosticsProvider = FutureProvider<List<DiagnosticCheck>>((ref) {
  // Recomputed along with each device scan.
  ref.watch(devicesProvider);
  return ref.watch(environmentDiagnosticsProvider).run();
  // A failed run is shown as such; the next scan runs it again.
}, retry: (_, _) => null);
