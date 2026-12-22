import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/device.dart';
import '../domain/device_snapshot.dart';
import 'devices_notifier.dart';

/// Ids of the devices that disappeared during this session: [DeviceStatus.ok]
/// in an earlier scan, [DeviceStatus.missing] in the last one. A device that
/// was never found is not lost, and one that comes back stops being lost.
///
/// Session memory only: nothing is persisted, and it does not depend on the
/// alerts (which can be switched off).
class LostDevicesNotifier extends Notifier<Set<String>> {
  final _seenOk = <String>{};

  @override
  Set<String> build() {
    ref.listen(devicesProvider, (_, next) => state = _lostIn(next));
    return _lostIn(ref.read(devicesProvider));
  }

  Set<String> _lostIn(DeviceSnapshot? snapshot) {
    final lost = <String>{};
    for (final device in snapshot?.devices ?? const []) {
      if (device.status == DeviceStatus.ok) {
        _seenOk.add(device.id);
      } else if (device.status == DeviceStatus.missing &&
          _seenOk.contains(device.id)) {
        lost.add(device.id);
      }
    }
    return lost;
  }
}

final lostDevicesProvider = NotifierProvider<LostDevicesNotifier, Set<String>>(
  LostDevicesNotifier.new,
);
