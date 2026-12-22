import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/engine/engine_provider.dart';
import '../../../core/engine/engine_state.dart';
import '../../../core/engine/engine_state_notifier.dart';
import '../domain/device.dart';
import '../domain/device_snapshot.dart';
import 'messages/rescan_devices.dart';
import 'messages/devices_changed.dart';

/// Last scan received from the engine (`null` until the first scan). Its
/// devices become unavailable when the engine dies.
class DevicesNotifier extends Notifier<DeviceSnapshot?> {
  @override
  DeviceSnapshot? build() {
    final engine = ref.watch(engineProvider);
    final sub = engine.events.listen((e) {
      if (e is DevicesChanged) state = e.snapshot;
    });
    ref.onDispose(sub.cancel);
    final last = engine.lastEvent<DevicesChanged>()?.snapshot;
    return ref.watch(engineStateProvider) == EngineState.lost
        ? _withoutEngine(last)
        : last;
  }

  /// Nothing drives the devices once the engine is dead, so none of them is
  /// connected any more; a problem already found keeps its own status.
  static DeviceSnapshot? _withoutEngine(DeviceSnapshot? last) => last == null
      ? null
      : DeviceSnapshot(
          devices: [
            for (final device in last.devices)
              device.status == DeviceStatus.ok
                  ? device.copyWith(status: DeviceStatus.unavailable)
                  : device,
          ],
          conflicts: last.conflicts,
          scannedAt: last.scannedAt,
        );

  void rescan() => ref.read(engineProvider).send(const RescanDevices());
}

final devicesProvider = NotifierProvider<DevicesNotifier, DeviceSnapshot?>(
  DevicesNotifier.new,
);
