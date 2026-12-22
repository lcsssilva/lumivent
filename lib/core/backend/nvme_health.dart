import 'nvme_fault.dart';
import 'nvme_smart_data.dart';

/// Identity and SMART state of one NVMe SSD. Either [smart] or [fault]
/// explains the health; neither is a made-up value.
class NvmeHealth {
  const NvmeHealth({
    required this.controller,
    required this.model,
    required this.serial,
    required this.firmware,
    this.capacityBytes,
    this.smart,
    this.fault,
  });

  /// `nvme0`, `nvme1`, ...
  final String controller;
  final String model;
  final String serial;
  final String firmware;
  final int? capacityBytes;
  final NvmeSmartData? smart;
  final NvmeFault? fault;
}
