/// Anything that has a geographic zone (1–4) and an elevation category (1–3).
abstract interface class Profiled {
  int get zone;
  int get elevation;
}

/// Zone + elevation pair. Twelve profiles exist (4 zones × 3 elevations).
class Profile implements Profiled {
  const Profile(this.zone, this.elevation);

  @override
  final int zone;
  @override
  final int elevation;

  @override
  bool operator ==(Object other) =>
      other is Profile && other.zone == zone && other.elevation == elevation;

  @override
  int get hashCode => Object.hash(zone, elevation);

  @override
  String toString() => 'Z$zone/V$elevation';
}

enum CardType {
  nature('prirodni'),
  historical('historicka'),
  technical('technicka'),
  city('mesto');

  const CardType(this.key);

  /// Key used in `karetni_vyslap_karty.json` (`typ`).
  final String key;

  static CardType? fromKey(String key) {
    for (final type in values) {
      if (type.key == key) return type;
    }
    return null;
  }
}

/// Translated card texts for one language (assets/data/card_translations.json).
class CardText {
  const CardText({
    required this.name,
    required this.region,
    this.caption,
    this.fact,
  });

  final String name;
  final String region;
  final String? caption;
  final String? fact;
}

/// Language codes that have card translations besides Czech.
const translatedCardLanguages = ['en', 'de'];

class GameCard implements Profiled {
  const GameCard({
    required this.id,
    required this.name,
    required this.type,
    required this.zone,
    required this.elevation,
    required this.region,
    this.caption,
    this.elevationMeters,
    this.fact,
    this.wikiUrl,
    this.imageUrl,
    this.translations = const {},
  });

  final int id;

  /// Czech name from karetni_vyslap_karty.json.
  final String name;
  final CardType type;
  @override
  final int zone;
  @override
  final int elevation;

  /// Czech region name; also the key used to match map shapes.
  final String region;
  final String? caption;
  final int? elevationMeters;
  final String? fact;
  final String? wikiUrl;
  final String? imageUrl;

  /// Card texts by language code (en, de). Empty when not loaded.
  final Map<String, CardText> translations;

  Profile get profile => Profile(zone, elevation);

  /// Locally bundled illustration (downloaded by `tool/fetch_card_images.dart`).
  String get assetPath => 'assets/cards/c${id.toString().padLeft(3, '0')}.webp';

  CardText? _text(String languageCode) =>
      languageCode == 'cs' ? null : translations[languageCode];

  String _pick(String? translated, String czech) =>
      translated != null && translated.trim().isNotEmpty ? translated : czech;

  /// Card title in [languageCode], falling back to Czech.
  String localizedName(String languageCode) =>
      _pick(_text(languageCode)?.name, name);

  /// Short subtitle in [languageCode], falling back to Czech.
  String? localizedSubtitle(String languageCode) {
    final translated = _text(languageCode)?.caption;
    if (translated != null && translated.trim().isNotEmpty) return translated;
    return caption;
  }

  /// Region name in [languageCode], falling back to Czech.
  String localizedRegion(String languageCode) =>
      _pick(_text(languageCode)?.region, region);

  /// Fact text in [languageCode], falling back to Czech.
  String? localizedFact(String languageCode) {
    final translated = _text(languageCode)?.fact;
    if (translated != null && translated.trim().isNotEmpty) return translated;
    return fact;
  }

  /// Copy of this card with [translations] attached.
  GameCard withTranslations(Map<String, CardText> translations) => GameCard(
    id: id,
    name: name,
    type: type,
    zone: zone,
    elevation: elevation,
    region: region,
    caption: caption,
    elevationMeters: elevationMeters,
    fact: fact,
    wikiUrl: wikiUrl,
    imageUrl: imageUrl,
    translations: translations,
  );

  @override
  bool operator ==(Object other) => other is GameCard && other.id == id;

  @override
  int get hashCode => id.hashCode;

  /// Deliberately omits zone and elevation so hidden attributes never end up
  /// in logs or debug output.
  @override
  String toString() => 'GameCard($id, $name)';
}
