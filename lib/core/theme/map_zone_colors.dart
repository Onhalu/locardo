import 'package:material_ui/material_ui.dart';

import 'brand_colors.dart';

/// Sequential greens, Z1 lightest (west) → Z4 darkest (east). Opaque fills.
Color mapZoneFill(int zone) => switch (zone) {
  1 => BrandColors.mapZ1,
  2 => BrandColors.mapZ2,
  3 => BrandColors.mapZ3,
  _ => BrandColors.mapZ4,
};

/// Route stroke: a solid forest line when the leg is valid, a dashed error
/// line when it is not. Shape carries the meaning together with the colour.
@immutable
class MapLegStyle {
  const MapLegStyle({required this.dashed, required this.color});

  final bool dashed;
  final Color color;

  static MapLegStyle forTransition(bool valid) => valid
      ? const MapLegStyle(dashed: false, color: BrandColors.forest)
      : const MapLegStyle(dashed: true, color: BrandColors.error);
}
