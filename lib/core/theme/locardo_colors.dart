import 'package:material_ui/material_ui.dart';

import 'brand_colors.dart';

@immutable
class LocardoColors extends ThemeExtension<LocardoColors> {
  const LocardoColors({
    required this.cardSurface,
    required this.cardFrame,
    required this.badgeZoneFill,
    required this.badgeElevationFill,
    required this.successFill,
    required this.errorFill,
    required this.mutedText,
  });

  static final light = LocardoColors(
    cardSurface: BrandColors.neutral,
    cardFrame: BrandColors.forest,
    badgeZoneFill: BrandColors.sage,
    badgeElevationFill: BrandColors.beige,
    successFill: Color.alphaBlend(
      BrandColors.sage.withValues(alpha: 0.18),
      BrandColors.cream,
    ),
    errorFill: Color.alphaBlend(
      BrandColors.error.withValues(alpha: 0.10),
      BrandColors.cream,
    ),
    mutedText: BrandColors.bark,
  );

  final Color cardSurface;
  final Color cardFrame;
  final Color badgeZoneFill;
  final Color badgeElevationFill;
  final Color successFill;
  final Color errorFill;
  final Color mutedText;

  @override
  LocardoColors copyWith({
    Color? cardSurface,
    Color? cardFrame,
    Color? badgeZoneFill,
    Color? badgeElevationFill,
    Color? successFill,
    Color? errorFill,
    Color? mutedText,
  }) => LocardoColors(
    cardSurface: cardSurface ?? this.cardSurface,
    cardFrame: cardFrame ?? this.cardFrame,
    badgeZoneFill: badgeZoneFill ?? this.badgeZoneFill,
    badgeElevationFill: badgeElevationFill ?? this.badgeElevationFill,
    successFill: successFill ?? this.successFill,
    errorFill: errorFill ?? this.errorFill,
    mutedText: mutedText ?? this.mutedText,
  );

  @override
  LocardoColors lerp(ThemeExtension<LocardoColors>? other, double t) {
    if (other is! LocardoColors) return this;
    return LocardoColors(
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      cardFrame: Color.lerp(cardFrame, other.cardFrame, t)!,
      badgeZoneFill: Color.lerp(badgeZoneFill, other.badgeZoneFill, t)!,
      badgeElevationFill: Color.lerp(
        badgeElevationFill,
        other.badgeElevationFill,
        t,
      )!,
      successFill: Color.lerp(successFill, other.successFill, t)!,
      errorFill: Color.lerp(errorFill, other.errorFill, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
    );
  }
}

extension LocardoColorsX on BuildContext {
  LocardoColors get colors => Theme.of(this).extension<LocardoColors>()!;
}
