/// Hardware screens: the component list and the component detail. Sensor
/// card texts (CPU, GPU, SSD…) stay in the monitoring catalog and device
/// status and issue texts in the devices catalog.
abstract class HardwareStrings {
  const HardwareStrings();

  // Components.
  String get cpu;
  String get gpu;
  String get motherboard;
  String get memory;
  String get storage;
  String get fanHub;

  // Sensor availability of a component.
  String get sensors;
  String get sensorsWaiting;
  String get sensorsNoReading;
  String get sensorsStale;
  String get sensorsLive;

  // Device availability of a component (RGB or fan hub device).
  String get device;
  String get deviceDetecting;
  String get deviceNotDetected;

  // Capabilities.
  String get capabilities;
  String get noCapabilities;
  String capabilityUnavailable(String capability);
  String get capTemperature;
  String get capFanSpeed;
  String get capUsage;
  String get capClock;
  String get capPower;
  String get capMemoryUsage;
  String get capStorageHealth;
  String get capFanControl;
  String get capLighting;
  String get capHardwareEffects;

  // Detail.
  String get devices;
  String get lightingOutputs;
  String get waitingOutputStatus;
  String get outputAvailable;
  String get outputUnavailable;
  String get outputUnsupported;
  String get opensDetails;
  String get back;
  String get notFoundTitle;
  String notFoundBody(String id);
}
