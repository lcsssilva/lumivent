/// A card of the dashboard that opens its own screen. The dashboard cannot
/// know the app's routes, so the view reports the section and the router maps
/// it to a destination.
enum DashboardSection { cpu, gpu, memory, cooling, lighting, storage, alerts }
