/// What the tachometers showed about the AL V2 hub ports: fans spinning on
/// [port], which had none.
///
/// With [from] the fans of that port went silent at the same time, so the
/// chain was moved from [from] to [port] and its settings follow it. With
/// [ambiguous] several ports went silent: [port] starts with its own settings
/// and the user has to check them.
class FanPortChange {
  const FanPortChange({required this.port, this.from, this.ambiguous = false});

  final int port;
  final int? from;
  final bool ambiguous;

  bool get moved => from != null;

  @override
  bool operator ==(Object other) =>
      other is FanPortChange &&
      other.port == port &&
      other.from == from &&
      other.ambiguous == ambiguous;

  @override
  int get hashCode => Object.hash(port, from, ambiguous);

  @override
  String toString() =>
      'FanPortChange(port: $port, from: $from, ambiguous: $ambiguous)';
}
