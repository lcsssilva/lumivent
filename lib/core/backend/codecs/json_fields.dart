// Field readers shared by the contract codecs. Each returns `null` for a value
// of the wrong type, so a decoder can reject the item instead of guessing.

/// [json] as a string-keyed map, or `null` when it is not a map.
Map<String, Object?>? jsonMap(Object? json) {
  if (json is! Map) return null;
  return {
    for (final entry in json.entries)
      if (entry.key is String) entry.key as String: entry.value,
  };
}

/// The enum value of [values] whose stable `name` is [name].
T? jsonEnum<T extends Enum>(List<T> values, Object? name) {
  if (name is! String) return null;
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

DateTime? jsonDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// A finite number; NaN, infinities, and non-numbers give `null`.
double? jsonFinite(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;

/// An integer in `[min, max]`; other numbers and types give `null`.
int? jsonInt(Object? value, {int min = 0, int? max}) {
  if (value is! int || value < min) return null;
  if (max != null && value > max) return null;
  return value;
}

/// Whether an optional key is present with a value [decoded] could not read.
/// A missing key (or `null`) is fine; a present, malformed one rejects the
/// item.
bool jsonMalformed(Map<String, Object?> map, String key, Object? decoded) =>
    map[key] != null && decoded == null;
