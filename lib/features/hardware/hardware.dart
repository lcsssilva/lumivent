/// Public API of the hardware feature: the component list and the component
/// detail screens.
///
/// Hardware is its own feature, not a part of `monitoring` or `devices`: it
/// reads the sensors (`monitoring`), the device scan (`devices`), and the
/// lighting output status (`lighting`), and `lighting` already imports
/// `monitoring`, so putting it inside either would create a dependency cycle
/// between features. It imports the others only through their public APIs and
/// owns no state of its own. It also exposes which metrics each component
/// reads and its name, so `history` groups readings the way this screen does.
/// The screens report ids (`cpu`, `fan-hub`…) and
/// the router maps them to addresses, because a feature cannot import
/// `lib/app/`.
library;

export 'presentation/views/hardware_detail_view.dart' show HardwareDetailView;
export 'presentation/views/hardware_view.dart' show HardwareView;
export 'presentation/hardware_labels.dart' show componentIcon, componentName;
export 'presentation/hardware_sensor_metrics.dart' show hardwareMetricIds;
export 'presentation/view_models/hardware_component_id.dart'
    show HardwareComponentId;
