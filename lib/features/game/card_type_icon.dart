import 'package:material_ui/material_ui.dart';

import '../../domain/game_card.dart';

/// Location-type bevel from the final_v2 set.
///
/// The PNGs already carry their bevel colours (`#374833`, `#5E7457`,
/// `#A3B59D`, `#24301F`). Do not tint them with [Color] or a blend mode.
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
    CardType.nature => 'assets/icons/place_type_nature.png',
    CardType.historical => 'assets/icons/place_type_historical.png',
    CardType.technical => 'assets/icons/place_type_technical.png',
    CardType.city => 'assets/icons/place_type_city.png',
  };

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetFor(type),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
