import 'rgb_output_family.dart';

/// Frames one output family sent in the last second.
class RgbLoopStats {
  const RgbLoopStats({required this.family, required this.fps, this.sendMs});

  final RgbOutputFamily family;
  final double fps;

  /// Mean send time; `null` when no frame went out.
  final double? sendMs;
}
