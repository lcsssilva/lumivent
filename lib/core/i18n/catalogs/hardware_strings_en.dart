import 'hardware_strings.dart';

class HardwareStringsEn extends HardwareStrings {
  const HardwareStringsEn();

  @override
  String get cpu => 'CPU';
  @override
  String get gpu => 'GPU';
  @override
  String get motherboard => 'Motherboard';
  @override
  String get memory => 'Memory';
  @override
  String get storage => 'Storage';
  @override
  String get fanHub => 'Fan hub';
  @override
  String get sensors => 'Sensors';
  @override
  String get sensorsWaiting => 'Waiting';
  @override
  String get sensorsNoReading => 'No reading';
  @override
  String get sensorsStale => 'Stale';
  @override
  String get sensorsLive => 'Live';
  @override
  String get device => 'Device';
  @override
  String get deviceDetecting => 'Detecting…';
  @override
  String get deviceNotDetected => 'Not detected';
  @override
  String get capabilities => 'Capabilities';
  @override
  String get noCapabilities => 'None available';
  @override
  String capabilityUnavailable(String capability) =>
      '$capability (unavailable)';
  @override
  String get capTemperature => 'Temperature';
  @override
  String get capFanSpeed => 'Fan speed';
  @override
  String get capUsage => 'Usage';
  @override
  String get capClock => 'Clock';
  @override
  String get capPower => 'Power';
  @override
  String get capMemoryUsage => 'Memory usage';
  @override
  String get capStorageHealth => 'SSD health (SMART)';
  @override
  String get capFanControl => 'Fan control';
  @override
  String get capLighting => 'RGB lighting';
  @override
  String get capHardwareEffects => 'Hardware effects';
  @override
  String get devices => 'Devices';
  @override
  String get lightingOutputs => 'Lighting output';
  @override
  String get waitingOutputStatus => 'Waiting for the output status…';
  @override
  String get outputAvailable => 'Available';
  @override
  String get outputUnavailable => 'Unavailable';
  @override
  String get outputUnsupported => 'Unsupported';
  @override
  String get opensDetails => 'Opens the component details';
  @override
  String get back => 'Back to hardware';
  @override
  String get notFoundTitle => 'Component not found';
  @override
  String notFoundBody(String id) =>
      'There is no hardware component called "$id".';
}
