import 'package:lumivent/features/system/system.dart';

/// Environment diagnostics that always return the given [checks].
class FixedDiagnostics implements EnvironmentDiagnostics {
  const FixedDiagnostics(this.checks);

  final List<DiagnosticCheck> checks;

  @override
  List<DiagnosticCheck> run() => checks;
}
