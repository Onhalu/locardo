import 'package:material_ui/material_ui.dart';

import '../../core/theme/brand_colors.dart';
import '../../domain/game_card.dart';

/// Karetní výšlap location-type pictogram, tinted in place.
class CardTypeIcon extends StatelessWidget {
  const CardTypeIcon({
    super.key,
    required this.type,
    required this.size,
    this.semanticLabel,
  });

  final CardType type;
  final double size;
  final String? semanticLabel;

  static String assetFor(CardType type) => switch (type) {
    CardType.nature => 'assets/icons/ikon_prirodni.png',
    CardType.historical => 'assets/icons/ikon_historicka.png',
    CardType.technical => 'assets/icons/ikon_technicka.png',
    CardType.city => 'assets/icons/ikon_mesto.png',
  };

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetFor(type),
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: BrandColors.forest,
      colorBlendMode: BlendMode.srcIn,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
