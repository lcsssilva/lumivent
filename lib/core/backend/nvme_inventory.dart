import 'nvme_health.dart';

/// The SSDs seen in one scan and when it was read.
class NvmeInventory {
  const NvmeInventory({required this.ssds, required this.readAt});

  final List<NvmeHealth> ssds;
  final DateTime readAt;
}
