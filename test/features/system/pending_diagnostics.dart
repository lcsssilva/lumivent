import 'dart:async';

import 'package:lumivent/features/system/system.dart';

/// Environment diagnostics that answer when the test completes each run.
class PendingDiagnostics implements EnvironmentDiagnostics {
  final runs = <Completer<List<DiagnosticCheck>>>[];

  @override
  Future<List<DiagnosticCheck>> run() {
    final run = Completer<List<DiagnosticCheck>>();
    runs.add(run);
    return run.future;
  }
}
