import 'package:lumivent/features/monitoring/monitoring.dart';

/// A source that returns the values set by the test.
class ScriptedSource implements SensorSource {
  ScriptedSource(this.values);

  Map<String, double> values;

  @override
  Map<String, double> read() => values;

  @override
  void dispose() {}
}
