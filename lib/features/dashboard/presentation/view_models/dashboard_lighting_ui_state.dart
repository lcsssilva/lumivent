import '../../../../core/i18n/app_strings.dart';
import 'dashboard_tone.dart';

/// RGB card: the active effect and how many lighting outputs work.
class DashboardLightingUiState {
  const DashboardLightingUiState({
    required this.argbOff,
    required this.effectId,
    required this.effectTitle,
    required this.brightnessPercent,
    required this.hasStatus,
    required this.total,
    required this.available,
    required this.unavailable,
  });

  /// All ARGB is turned off.
  final bool argbOff;

  /// `LightingConfig.effectId` of the active effect.
  final String effectId;

  /// Name of the effect when the catalog has no label for [effectId].
  final String effectTitle;
  final int brightnessPercent;

  /// The engine has reported the output status.
  final bool hasStatus;

  /// Outputs the lighting screen lists.
  final int total;

  /// Outputs that are ready (driver initialized); this does not say the
  /// current configuration reached them.
  final int available;

  /// Outputs absent, without permission, or blocked by a guard.
  final int unavailable;

  /// The engine has not reported the output status yet.
  bool get waiting => !hasStatus;

  /// The engine reported and lists no output.
  bool get empty => hasStatus && total == 0;

  DashboardTone get tone => argbOff
      ? DashboardTone.muted
      : unavailable > 0
      ? DashboardTone.warning
      : DashboardTone.normal;

  String effectText(AppStrings strings) =>
      strings.lighting.effectLabel(effectId, effectTitle);

  @override
  bool operator ==(Object other) =>
      other is DashboardLightingUiState &&
      other.argbOff == argbOff &&
      other.effectId == effectId &&
      other.effectTitle == effectTitle &&
      other.brightnessPercent == brightnessPercent &&
      other.hasStatus == hasStatus &&
      other.total == total &&
      other.available == available &&
      other.unavailable == unavailable;

  @override
  int get hashCode => Object.hash(
    argbOff,
    effectId,
    effectTitle,
    brightnessPercent,
    hasStatus,
    total,
    available,
    unavailable,
  );
}
