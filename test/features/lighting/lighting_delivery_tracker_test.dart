import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/lighting/application/status/light_output_delivery.dart';
import 'package:lumivent/features/lighting/application/status/light_output_state.dart';
import 'package:lumivent/features/lighting/application/status/lighting_delivery_tracker.dart';
import 'package:lumivent/features/lighting/domain/light_device.dart';

void main() {
  const gpu = LightDeviceId.gpu;

  test('every device starts pending', () {
    final tracker = LightingDeliveryTracker();
    for (final id in LightDeviceId.values) {
      expect(tracker.deliveryOf(id), LightOutputDelivery.pending);
    }
  });

  test('an accepted write of the current generation marks it sent', () {
    final tracker = LightingDeliveryTracker();
    expect(tracker.accept(gpu, tracker.generationOf(gpu)), isTrue);
    expect(tracker.deliveryOf(gpu), LightOutputDelivery.sent);
    // Already sent: not a change, so nothing is published.
    expect(tracker.accept(gpu, tracker.generationOf(gpu)), isFalse);
  });

  test('invalidating makes it pending and reports only real changes', () {
    final tracker = LightingDeliveryTracker()
      ..accept(gpu, 0)
      ..accept(LightDeviceId.ram1, 0);
    expect(tracker.invalidate([gpu, LightDeviceId.chassis]), isTrue);
    expect(tracker.deliveryOf(gpu), LightOutputDelivery.pending);
    expect(tracker.deliveryOf(LightDeviceId.ram1), LightOutputDelivery.sent);
    // The chassis was already pending and the GPU now is too.
    expect(tracker.invalidate([gpu, LightDeviceId.chassis]), isFalse);
  });

  test('a write composed under an older generation is ignored', () {
    final tracker = LightingDeliveryTracker();
    final composed = tracker.generationOf(gpu);
    tracker.invalidate([gpu]);
    expect(tracker.accept(gpu, composed), isFalse);
    expect(tracker.deliveryOf(gpu), LightOutputDelivery.pending);
    expect(tracker.accept(gpu, tracker.generationOf(gpu)), isTrue);
  });

  test('generations are per device', () {
    final tracker = LightingDeliveryTracker()..invalidate([gpu]);
    expect(tracker.generationOf(LightDeviceId.ram1), 0);
    expect(tracker.accept(LightDeviceId.ram1, 0), isTrue);
  });

  test('every family lists its own devices, covering all of them once', () {
    final all = [
      for (final family in OutputFamily.values) ...devicesOfFamily(family),
    ];
    expect(all.toSet(), LightDeviceId.values.toSet());
    expect(all.length, LightDeviceId.values.length);
  });
}
