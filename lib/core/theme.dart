import 'package:material_ui/material_ui.dart';

import '../domain/game_card.dart';
import '../l10n/app_localizations.dart';

export 'theme/app_theme.dart';
export 'theme/brand_colors.dart';
export 'theme/locardo_colors.dart';
export 'theme/map_zone_colors.dart';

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

/// Vector fallback kept for non-card UI. Cards use the Karetní výšlap pictograms.
IconData typeIcon(CardType type) => switch (type) {
  CardType.nature => Icons.park_outlined,
  CardType.historical => Icons.account_balance_outlined,
  CardType.technical => Icons.precision_manufacturing_outlined,
  CardType.city => Icons.location_city_outlined,
};
