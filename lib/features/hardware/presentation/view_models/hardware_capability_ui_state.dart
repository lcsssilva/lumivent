import 'hardware_capability.dart';

/// A capability of a component and whether it is usable now.
class HardwareCapabilityUiState {
  const HardwareCapabilityUiState(this.capability, {required this.usable});

  final HardwareCapability capability;

  /// Read, or offered by a device that is connected.
  final bool usable;

  @override
  bool operator ==(Object other) =>
      other is HardwareCapabilityUiState &&
      other.capability == capability &&
      other.usable == usable;

  @override
  int get hashCode => Object.hash(capability, usable);
}
