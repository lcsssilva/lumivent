import 'rgb_device_status.dart';
import 'rgb_loop_stats.dart';

/// Output status of every lighting device and the loop rate.
class LightingTelemetry {
  const LightingTelemetry({
    required this.devices,
    required this.fps,
    this.loops = const [],
  });

  final List<RgbDeviceStatus> devices;

  /// Frames per second the LED loop reached in the last second.
  final double fps;
  final List<RgbLoopStats> loops;
}
