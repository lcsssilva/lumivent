import '../../domain/light_device.dart';
import 'light_output_delivery.dart';
import 'light_output_state.dart';

/// Devices driven by [family].
List<LightDeviceId> devicesOfFamily(OutputFamily family) => switch (family) {
  OutputFamily.fans => [
    for (final id in LightDeviceId.values)
      if (id.isFan) id,
  ],
  OutputFamily.ite => const [LightDeviceId.chassis, LightDeviceId.motherboard],
  OutputFamily.ram => const [LightDeviceId.ram1, LightDeviceId.ram2],
  OutputFamily.gpu => const [LightDeviceId.gpu],
};

/// Records, per device, whether the current configuration had an accepted
/// write.
///
/// Every device has a generation. A configuration change (or a driver drop or
/// re-init) that affects it calls [invalidate]: the generation moves on and the
/// device is pending. A writer reads [generationOf] before it composes what it
/// sends and calls [accept] with that value when the write is accepted; an
/// older generation (a frame that was in flight during the change) is ignored,
/// so it never marks the new configuration as sent. Both methods return
/// whether the delivery state changed, so callers publish only real changes.
class LightingDeliveryTracker {
  final _generation = {for (final id in LightDeviceId.values) id: 0};
  final _sent = <LightDeviceId>{};

  int generationOf(LightDeviceId id) => _generation[id]!;

  LightOutputDelivery deliveryOf(LightDeviceId id) => _sent.contains(id)
      ? LightOutputDelivery.sent
      : LightOutputDelivery.pending;

  /// [ids] must be written again: their delivery is pending from now on.
  bool invalidate(Iterable<LightDeviceId> ids) {
    var changed = false;
    for (final id in ids) {
      _generation[id] = _generation[id]! + 1;
      changed = _sent.remove(id) || changed;
    }
    return changed;
  }

  /// A write composed under [generation] was accepted (or its output equals
  /// what the device already shows).
  bool accept(LightDeviceId id, int generation) =>
      generation == _generation[id] && _sent.add(id);
}
