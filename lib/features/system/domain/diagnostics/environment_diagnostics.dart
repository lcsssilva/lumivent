import 'dart:async';

import 'diagnostic_check.dart';

/// Port for environment checks.
abstract interface class EnvironmentDiagnostics {
  FutureOr<List<DiagnosticCheck>> run();
}
