/// Public API of the dashboard feature: the machine summary screen.
///
/// The dashboard is its own feature, not a part of `monitoring`: it reads
/// monitoring, fans, lighting, and devices, and `fans` and `lighting` already
/// import `monitoring`, so a dashboard inside `monitoring` would create a
/// dependency cycle between features. It imports the others only through their
/// public APIs and owns no state of its own.
library;

export 'presentation/view_models/dashboard_section.dart' show DashboardSection;
export 'presentation/views/dashboard_view.dart' show DashboardView;
