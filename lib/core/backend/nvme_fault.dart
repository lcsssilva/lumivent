/// Why SMART data could not be read.
enum NvmeFaultKind {
  helperMissing,
  helperFailed,
  helperExit,
  invalidResponse,
  device,
}

/// A failure to read the SMART log of one SSD.
class NvmeFault {
  const NvmeFault(this.kind, {this.message, this.exitCode, this.stderr});

  final NvmeFaultKind kind;
  final String? message;
  final int? exitCode;
  final String? stderr;
}
