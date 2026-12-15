import 'dart:convert';

import '../domain/game_card.dart';

class CardDataException implements Exception {
  CardDataException(this.errors);

  final List<String> errors;

  @override
  String toString() => 'Invalid card data:\n${errors.join('\n')}';
}

class ParsedCards {
  const ParsedCards({
    required this.cards,
    required this.dataVersion,
    required this.warnings,
  });

  final List<GameCard> cards;
  final String? dataVersion;

  /// Non-fatal issues, e.g. a card without an illustration URL.
  final List<String> warnings;
}

const expectedCardCount = 100;

/// Parses and validates `karetni_vyslap_karty.json`.
///
/// Throws [CardDataException] listing every problem found. Invalid records are
/// never silently corrected.
ParsedCards parseCards(String source, {int expectedCount = expectedCardCount}) {
  final errors = <String>[];
  final warnings = <String>[];

  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException catch (e) {
    throw CardDataException(['JSON cannot be parsed: ${e.message}']);
  }
  if (decoded is! Map<String, dynamic> || decoded['karty'] is! List) {
    throw CardDataException(['Missing top-level "karty" list.']);
  }

  final cards = <GameCard>[];
  final ids = <int>{};
  final rawCards = decoded['karty'] as List;
  for (var i = 0; i < rawCards.length; i++) {
    final raw = rawCards[i];
    if (raw is! Map<String, dynamic>) {
      errors.add('Record #$i is not an object.');
      continue;
    }
    final label = 'Card ${raw['id'] ?? '#$i'}';
    final cardErrors = <String>[];

    final id = raw['id'];
    final name = raw['nazev'];
    final typeKey = raw['typ'];
    final zone = raw['zona'];
    final elevation = raw['vyska'];
    final region = raw['kraj'];

    if (id is! int) cardErrors.add('$label: "id" must be an integer.');
    if (id is int && !ids.add(id)) cardErrors.add('$label: duplicate id.');
    if (name is! String || name.trim().isEmpty) {
      cardErrors.add('$label: "nazev" is missing.');
    }
    final type = typeKey is String ? CardType.fromKey(typeKey) : null;
    if (type == null) cardErrors.add('$label: invalid "typ" ($typeKey).');
    if (zone is! int || zone < 1 || zone > 4) {
      cardErrors.add('$label: "zona" must be 1–4 ($zone).');
    }
    if (elevation is! int || elevation < 1 || elevation > 3) {
      cardErrors.add('$label: "vyska" must be 1–3 ($elevation).');
    }
    if (region is! String || region.trim().isEmpty) {
      cardErrors.add('$label: "kraj" is missing.');
    }
    final imageUrl = raw['obrazek_url'];
    if (imageUrl is! String || imageUrl.isEmpty) {
      warnings.add('$label: "obrazek_url" is missing.');
    }

    if (cardErrors.isNotEmpty) {
      errors.addAll(cardErrors);
      continue;
    }
    cards.add(
      GameCard(
        id: id as int,
        name: (name as String).trim(),
        type: type!,
        zone: zone as int,
        elevation: elevation as int,
        region: (region as String).trim(),
        caption: raw['popisek'] as String?,
        elevationMeters: (raw['nadmorska_vyska_m'] as num?)?.round(),
        fact: raw['zajimavost'] as String?,
        wikiUrl: raw['wiki_url'] as String?,
        imageUrl: imageUrl is String && imageUrl.isNotEmpty ? imageUrl : null,
      ),
    );
  }

  if (rawCards.length != expectedCount) {
    errors.add('Expected $expectedCount cards, found ${rawCards.length}.');
  }
  if (errors.isNotEmpty) throw CardDataException(errors);

  return ParsedCards(
    cards: List.unmodifiable(cards),
    dataVersion: decoded['verze_dat'] as String?,
    warnings: warnings,
  );
}
