/// Composition-facing API of monitoring: its module and the NVMe SMART helper
/// lookup shared with other features. Imported only from other features'
/// `infrastructure/` and module files and from `lib/app/`; never from
/// `domain/`, `application/`, or `presentation/`.
library;

export 'monitoring_module.dart';
export 'infrastructure/nvme_ssd_reader.dart' show findNvmeSmartHelper;
