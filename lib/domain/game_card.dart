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
  });

  final int id;
  final String name;
  final CardType type;
  @override
  final int zone;
  @override
  final int elevation;
  final String region;
  final String? caption;
  final int? elevationMeters;
  final String? fact;
  final String? wikiUrl;
  final String? imageUrl;

  Profile get profile => Profile(zone, elevation);

  /// Locally bundled illustration (downloaded by `tool/fetch_card_images.dart`).
  String get assetPath => 'assets/cards/c${id.toString().padLeft(3, '0')}.webp';

  @override
  bool operator ==(Object other) => other is GameCard && other.id == id;

  @override
  int get hashCode => id.hashCode;

  /// Deliberately omits zone and elevation so hidden attributes never end up
  /// in logs or debug output.
  @override
  String toString() => 'GameCard($id, $name)';
}
