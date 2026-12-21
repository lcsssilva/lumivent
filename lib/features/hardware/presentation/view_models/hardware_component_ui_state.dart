import 'package:flutter/foundation.dart' show listEquals, setEquals;

import '../../../devices/devices.dart'
    show DeviceCapability, DeviceInfo, DeviceStatus, worstDevice;
import '../../../monitoring/monitoring.dart'
    show Metrics, SensorHistory, SsdInfo;
import '../hardware_sensor_metrics.dart';
import 'hardware_capability.dart';
import 'hardware_capability_ui_state.dart';
import 'hardware_component_id.dart';
import 'hardware_sensor_status.dart';

/// One component of the Hardware list: its identity, the availability of its
/// sensors and of its device (kept apart), and what it can do.
class HardwareComponentUiState {
  const HardwareComponentUiState({
    required this.id,
    required this.sensors,
    required this.models,
    required this.devices,
    required this.devicesKnown,
    required this.read,
    this.lostDevices = const {},
  });

  /// Builds the component [id] from what the app currently knows.
  ///
  /// [devices] is the device scan, `null` before the first one; [ssds] the
  /// NVMe readings, `null` before the first one.
  factory HardwareComponentUiState.of(
    HardwareComponentId id, {
    required SensorHistory history,
    required bool stale,
    required List<DeviceInfo>? devices,
    required List<SsdInfo>? ssds,
    Set<String> lostDevices = const {},
  }) {
    final read = <HardwareCapability>{};
    var anyRead = false;
    var waiting = history.latest == null;
    final models = <String>[];
    if (id == HardwareComponentId.storage) {
      waiting = ssds == null;
      for (final ssd in ssds ?? const <SsdInfo>[]) {
        anyRead = true;
        if (!models.contains(ssd.model)) models.add(ssd.model);
        if (history.seen(Metrics.ssdTemp(ssd.controller)) ||
            ssd.smart != null) {
          read.add(HardwareCapability.temperature);
        }
        if (ssd.smart != null) read.add(HardwareCapability.storageHealth);
      }
    } else {
      for (final MapEntry(:key, :value) in hardwareSensorMetrics(id).entries) {
        if (value.any(history.seen)) read.add(key);
      }
      anyRead = read.isNotEmpty;
    }
    final kind = id.deviceKind;
    final own = [
      if (kind != null)
        for (final d in devices ?? const <DeviceInfo>[])
          if (d.kind == kind) d,
    ];
    for (final d in own) {
      if (!models.contains(d.model)) models.add(d.model);
    }
    return HardwareComponentUiState(
      id: id,
      sensors: waiting
          ? HardwareSensorStatus.waiting
          : !anyRead
          ? HardwareSensorStatus.noReading
          : stale
          ? HardwareSensorStatus.stale
          : HardwareSensorStatus.live,
      models: models,
      devices: own,
      devicesKnown: devices != null,
      read: read,
      lostDevices: lostDevices,
    );
  }

  final HardwareComponentId id;
  final HardwareSensorStatus sensors;

  /// Real model names (devices, SSDs). Empty when no source gives one: the
  /// generic component name is then all the screen shows.
  final List<String> models;

  /// Devices of this component's kind in the last scan, including the ones
  /// that are missing or failed.
  final List<DeviceInfo> devices;

  /// The first device scan has finished.
  final bool devicesKnown;

  /// Ids of the devices that disappeared during this session.
  final Set<String> lostDevices;

  /// What the sensors of the component have reported.
  final Set<HardwareCapability> read;

  /// The component is expected to have a device (RGB or fan hub).
  bool get hasDeviceSlot => id.deviceKind != null;

  /// The worst status among the devices, `null` when there is none to report.
  DeviceStatus? get deviceStatus =>
      devices.isEmpty ? null : worstDevice(devices, lostDevices).status;

  /// The worst device is missing after having been connected in this session.
  bool get deviceLost =>
      devices.isNotEmpty && worstDevice(devices, lostDevices).lost;

  /// The first device that is not connected, for its issue text.
  DeviceInfo? get problemDevice =>
      devices.where((d) => d.status != DeviceStatus.ok).firstOrNull;

  String? get model => models.isEmpty ? null : models.join(', ');

  /// Sensor reads and driver capabilities in one list; a capability is usable
  /// when it was read or when a connected device offers it.
  List<HardwareCapabilityUiState> get capabilities {
    final usable = <HardwareCapability, bool>{for (final c in read) c: true};
    for (final device in devices) {
      for (final capability in device.capabilities) {
        final mapped = _fromDevice(capability);
        usable[mapped] =
            (usable[mapped] ?? false) || device.supports(capability);
      }
    }
    return [
      for (final c in HardwareCapability.values)
        if (usable[c] case final value?)
          HardwareCapabilityUiState(c, usable: value),
    ];
  }

  static HardwareCapability _fromDevice(DeviceCapability capability) =>
      switch (capability) {
        DeviceCapability.fanSpeedRead => HardwareCapability.fanSpeed,
        DeviceCapability.fanControl => HardwareCapability.fanControl,
        DeviceCapability.lighting => HardwareCapability.lighting,
        DeviceCapability.hardwareEffects => HardwareCapability.hardwareEffects,
      };

  @override
  bool operator ==(Object other) =>
      other is HardwareComponentUiState &&
      other.id == id &&
      other.sensors == sensors &&
      other.devicesKnown == devicesKnown &&
      setEquals(other.lostDevices, lostDevices) &&
      listEquals(other.models, models) &&
      listEquals(other.devices, devices) &&
      setEquals(other.read, read);

  @override
  int get hashCode => Object.hash(
    id,
    sensors,
    devicesKnown,
    Object.hashAll(lostDevices.toList()..sort()),
    Object.hashAll(models),
    Object.hashAll(devices),
    Object.hashAll([for (final c in read) c.index]..sort()),
  );
}
