// JSON shape of the device inventory. A device that cannot be read is dropped
// and a conflict that is not a string is ignored; a missing or malformed list
// or timestamp rejects the whole inventory, so an unreadable scan is never
// shown as "no devices".

import '../device_inventory.dart';
import 'backend_contract_codec.dart';
import 'json_fields.dart';

Map<String, Object?> encodeDeviceInventory(DeviceInventory inventory) => {
  'at': inventory.scannedAt.toUtc().toIso8601String(),
  'devices': [
    for (final device in inventory.devices) encodeDeviceDescriptor(device),
  ],
  'conflicts': inventory.conflicts,
};

DeviceInventory? decodeDeviceInventory(Object? json) {
  final map = jsonMap(json);
  final at = jsonDate(map?['at']);
  final devices = map?['devices'];
  if (map == null || at == null || devices is! List) return null;
  final conflicts = map['conflicts'];
  return DeviceInventory(
    scannedAt: at,
    devices: [for (final raw in devices) ?decodeDeviceDescriptor(raw)],
    conflicts: [
      if (conflicts is List)
        for (final name in conflicts)
          if (name is String && name.isNotEmpty) name,
    ],
  );
}
