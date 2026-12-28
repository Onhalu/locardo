import 'package:flutter/services.dart';

import '../domain/game_card.dart';
import 'card_parser.dart';
import 'card_translation_parser.dart';
import 'map_parser.dart';

class GameData {
  const GameData({
    required this.cards,
    required this.coordinates,
    required this.regions,
    required this.localImages,
  });

  final List<GameCard> cards;
  final Map<int, GeoPoint> coordinates;
  final List<RegionShape> regions;

  /// Card illustrations present in the bundle (see `tool/fetch_card_images.dart`).
  final Set<String> localImages;
}

const cardsAsset = 'karetni_vyslap_karty.json';
const coordinatesAsset = 'assets/data/card_coordinates.json';
const regionsAsset = 'assets/data/cz_regions.json';

/// Returns [cards] with EN/DE texts from [translations] attached.
List<GameCard> attachCardTranslations(
  List<GameCard> cards,
  Map<int, Map<String, CardText>> translations,
) => List.unmodifiable([
  for (final card in cards)
    card.withTranslations(translations[card.id] ?? const {}),
]);

/// Loads and validates everything the game needs. Throws [CardDataException]
/// when the card data is invalid.
Future<GameData> loadGameData(AssetBundle bundle) async {
  final parsed = parseCards(await bundle.loadString(cardsAsset));
  final coordinates = parseCoordinates(
    await bundle.loadString(coordinatesAsset),
  );
  final regions = parseRegions(await bundle.loadString(regionsAsset));
  final translations = parseCardTranslations(
    await bundle.loadString(cardTranslationsAsset),
    cardIds: parsed.cards.map((c) => c.id),
  );
  final cards = attachCardTranslations(parsed.cards, translations);

  final missingCoordinates = parsed.cards
      .where((c) => !coordinates.containsKey(c.id))
      .toList();
  if (missingCoordinates.isNotEmpty) {
    throw CardDataException([
      for (final card in missingCoordinates)
        'Card ${card.id}: missing coordinates in $coordinatesAsset.',
    ]);
  }

  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final localImages = manifest
      .listAssets()
      .where((a) => a.startsWith('assets/cards/'))
      .toSet();

  return GameData(
    cards: cards,
    coordinates: coordinates,
    regions: regions,
    localImages: localImages,
  );
}
