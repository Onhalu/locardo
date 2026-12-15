import 'package:material_ui/material_ui.dart';

import '../domain/game_card.dart';
import '../l10n/app_localizations.dart';

const _seed = Color(0xFF3F6B4A);

ThemeData buildTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
  useMaterial3: true,
);

/// Zone colours shared by the card backs, the map and the legend.
Color zoneColor(int zone) => switch (zone) {
  1 => const Color(0xFF3B7DD8),
  2 => const Color(0xFF3FA34D),
  3 => const Color(0xFFE0A030),
  _ => const Color(0xFFB0509E),
};

const validColor = Color(0xFF2E7D32);
const invalidColor = Color(0xFFC62828);

extension GameLabels on AppLocalizations {
  String zoneName(int zone) => switch (zone) {
    1 => zone1,
    2 => zone2,
    3 => zone3,
    _ => zone4,
  };

  String elevationName(int elevation) => switch (elevation) {
    1 => elevation1,
    2 => elevation2,
    _ => elevation3,
  };

  String typeName(CardType type) => switch (type) {
    CardType.nature => typeNature,
    CardType.historical => typeHistorical,
    CardType.technical => typeTechnical,
    CardType.city => typeCity,
  };
}

IconData typeIcon(CardType type) => switch (type) {
  CardType.nature => Icons.forest,
  CardType.historical => Icons.castle,
  CardType.technical => Icons.precision_manufacturing,
  CardType.city => Icons.location_city,
};
