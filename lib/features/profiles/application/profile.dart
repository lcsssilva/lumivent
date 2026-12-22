import '../../fans/fans.dart' show FansConfig;
import '../../lighting/lighting.dart' show LightingConfig, LightingConfigX;

/// A named snapshot of the fans and the lighting configuration.
///
/// It lives in `application/` because it holds the other features' domain
/// types, which the pure `domain/` layer of this feature may not reference.
/// The snapshot keeps the whole configuration; what describes the physical
/// installation is ignored when the profile is applied or compared (see
/// `FansConfig.withBehaviorOf` and `LightingConfigX.withBehaviorOf`).
class Profile {
  const Profile({
    required this.id,
    required this.name,
    required this.savedAt,
    required this.fans,
    required this.lighting,
  });

  final String id;
  final String name;
  final DateTime savedAt;
  final FansConfig fans;
  final LightingConfig lighting;

  /// Whether applying this profile to [currentFans] and [currentLighting]
  /// would change nothing. "Active" is never stored: this is the only test.
  bool matches(FansConfig currentFans, LightingConfig currentLighting) =>
      currentFans.hasBehaviorOf(fans) &&
      currentLighting.hasBehaviorOf(lighting);

  Profile copyWith({
    String? name,
    DateTime? savedAt,
    FansConfig? fans,
    LightingConfig? lighting,
  }) => Profile(
    id: id,
    name: name ?? this.name,
    savedAt: savedAt ?? this.savedAt,
    fans: fans ?? this.fans,
    lighting: lighting ?? this.lighting,
  );
}
