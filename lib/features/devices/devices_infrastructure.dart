/// Devices infrastructure shared with other features: the drivers the AL V2,
/// GPU, ITE, and Fury hardware needs. Imported only from other features'
/// `infrastructure/` and module files and from `lib/app/`; never from
/// `domain/`, `application/`, or `presentation/`.
library;

export 'infrastructure/drivers/alv2/alv2_hub_proxy.dart' show Alv2HubProxy;
export 'infrastructure/drivers/alv2/lighting.dart';
export 'infrastructure/drivers/alv2/alv2_port_writes.dart';
export 'infrastructure/drivers/alv2/alv2_mode_meta.dart';
export 'infrastructure/drivers/alv2/alv2_effect.dart';
export 'infrastructure/drivers/alv2/alv2_packet.dart' show Alv2Packet;
export 'infrastructure/drivers/alv2/alv2_port_write.dart' show Alv2PortWrite;
export 'infrastructure/drivers/alv2/protocol.dart' show alv2Groups, alv2MaxFans;
export 'infrastructure/drivers/gpu_gigabyte/gpu_controller.dart'
    show GpuController;
export 'infrastructure/drivers/gpu_gigabyte/gpu_exception.dart'
    show GpuException;
export 'infrastructure/drivers/gpu_gigabyte/protocol.dart';
export 'infrastructure/drivers/gpu_gigabyte/gpu_rgb.dart';
export 'infrastructure/drivers/gpu_gigabyte/gpu_guard_exception.dart';
export 'infrastructure/drivers/ite5702/ite_controller.dart' show IteController;
export 'infrastructure/drivers/ite5702/ite_hardware_effect.dart';
export 'infrastructure/drivers/ite5702/protocol.dart'
    show iteBoardZones, iteZoneCpu, iteZoneIoShield1, iteZoneIoShield2;
export 'infrastructure/drivers/kingston_fury/fury_controller.dart'
    show FuryController;
export 'infrastructure/drivers/kingston_fury/sm_bus_fury_bus.dart'
    show SmBusFuryBus;
export 'infrastructure/drivers/kingston_fury/protocol.dart'
    show furyBusName, furyColorBytes, furyLedCount;
export 'infrastructure/hardware_device_detector.dart'
    show HardwareDeviceDetector;
