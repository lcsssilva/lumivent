/// Public API of the history feature: the screen with the minimum, average, and
/// maximum of each sensor over the last minutes or hour.
///
/// It is presentation only, like `hardware` and `dashboard`: the trend itself
/// (a reduced one-hour series kept in memory, never on disk) belongs to
/// `monitoring`, and the grouping of metrics by component to `hardware`.
library;

export 'presentation/views/history_view.dart' show HistoryView;
