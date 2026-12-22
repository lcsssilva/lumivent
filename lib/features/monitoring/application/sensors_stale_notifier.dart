import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/sensor_sample.dart';
import 'monitoring_notifier.dart';

/// Current time used to judge the age of the latest sample. Overridden in
/// tests.
final sensorClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Age after which a sample is stale. Overridden in tests.
final sensorStaleAfterProvider = Provider<Duration>((ref) => sensorStaleAfter);

/// Whether the latest sample is older than [sensorStaleAfterProvider], meaning
/// sampling stopped. `false` before the first sample (there is nothing to
/// call old).
///
/// The age changes with time, not with events, so while the sample is fresh a
/// single timer is armed for the moment it turns stale; a new sample re-arms
/// it. Once stale, nothing runs until the next sample. The state is one bool,
/// so listeners rebuild only when it flips.
class SensorsStaleNotifier extends Notifier<bool> {
  Timer? _timer;

  @override
  bool build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(
      monitoringProvider.select((m) => m.latest?.at),
      (_, _) => state = _evaluate(),
    );
    return _evaluate();
  }

  bool _evaluate() {
    _timer?.cancel();
    final at = ref.read(monitoringProvider).latest?.at;
    if (at == null) return false;
    final staleAfter = ref.read(sensorStaleAfterProvider);
    final age = ref.read(sensorClockProvider)().difference(at);
    if (age > staleAfter) return true;
    // +1 ms so the age is strictly greater than the threshold when it fires.
    _timer = Timer(
      staleAfter - age + const Duration(milliseconds: 1),
      () => state = _evaluate(),
    );
    return false;
  }
}

final sensorsStaleProvider =
    NotifierProvider.autoDispose<SensorsStaleNotifier, bool>(
      SensorsStaleNotifier.new,
    );
