import 'dart:convert';

import '../domain/game_card.dart';

class CardTranslationException implements Exception {
  CardTranslationException(this.errors);

  final List<String> errors;

  @override
  String toString() => 'Invalid card translations:\n${errors.join('\n')}';
}

const cardTranslationsAsset = 'assets/data/card_translations.json';

/// Parses `assets/data/card_translations.json`.
///
/// Shape: `{ "id": { "en": { "nazev", "popisek", "kraj", "zajimavost" },
/// "de": { ... } }, ... }`. Every id in [cardIds] must have non-empty texts
/// for every language in [translatedCardLanguages].
Map<int, Map<String, CardText>> parseCardTranslations(
  String source, {
  required Iterable<int> cardIds,
}) {
  final errors = <String>[];
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException catch (e) {
    throw CardTranslationException(['JSON cannot be parsed: ${e.message}']);
  }
  if (decoded is! Map<String, dynamic>) {
    throw CardTranslationException([
      'Top level must be an object keyed by id.',
    ]);
  }

  String? field(Map<String, dynamic> m, String key) {
    final v = m[key];
    return v is String && v.trim().isNotEmpty ? v.trim() : null;
  }

  final result = <int, Map<String, CardText>>{};
  for (final id in cardIds) {
    final raw = decoded['$id'];
    if (raw is! Map<String, dynamic>) {
      errors.add('Card $id: missing translations.');
      continue;
    }
    final byLanguage = <String, CardText>{};
    for (final lang in translatedCardLanguages) {
      final t = raw[lang];
      if (t is! Map<String, dynamic>) {
        errors.add('Card $id: missing "$lang" translation.');
        continue;
      }
      final name = field(t, 'nazev');
      final caption = field(t, 'popisek');
      final region = field(t, 'kraj');
      final fact = field(t, 'zajimavost');
      for (final (key, value) in [
        ('nazev', name),
        ('popisek', caption),
        ('kraj', region),
        ('zajimavost', fact),
      ]) {
        if (value == null) {
          errors.add('Card $id ($lang): "$key" is missing or empty.');
        }
      }
      if (name == null || region == null) continue;
      byLanguage[lang] = CardText(
        name: name,
        region: region,
        caption: caption,
        fact: fact,
      );
    }
    result[id] = Map.unmodifiable(byLanguage);
  }

  if (errors.isNotEmpty) throw CardTranslationException(errors);
  return Map.unmodifiable(result);
}
