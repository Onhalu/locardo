import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/data/card_parser.dart';
import 'package:locardo/data/card_translation_parser.dart';
import 'package:locardo/data/game_data.dart';
import 'package:locardo/domain/game_card.dart';

void main() {
  final cards = parseCards(File('karetni_vyslap_karty.json').readAsStringSync())
      .cards;
  final source = File(cardTranslationsAsset).readAsStringSync();

  group('card_translations.json', () {
    test('parses and covers all 100 cards in en and de', () {
      final translations = parseCardTranslations(
        source,
        cardIds: cards.map((c) => c.id),
      );
      expect(cards.map((c) => c.id).toSet(), {
        for (var i = 1; i <= 100; i++) i,
      });
      expect(translations.keys.toSet(), cards.map((c) => c.id).toSet());
      final raw = jsonDecode(source) as Map<String, dynamic>;
      expect(raw.keys.toSet(), {for (var i = 1; i <= 100; i++) '$i'});
      for (final card in cards) {
        for (final lang in translatedCardLanguages) {
          final t = translations[card.id]![lang];
          expect(t, isNotNull, reason: 'card ${card.id} $lang');
          final fields =
              (raw['${card.id}'] as Map<String, dynamic>)[lang]
                  as Map<String, dynamic>;
          for (final key in ['nazev', 'popisek', 'kraj', 'zajimavost']) {
            final value = fields[key];
            expect(
              value is String && value.trim().isNotEmpty,
              isTrue,
              reason: 'card ${card.id} $lang $key',
            );
          }
        }
      }
    });

    test('regions use one consistent name per Czech region', () {
      final translations = parseCardTranslations(
        source,
        cardIds: cards.map((c) => c.id),
      );
      for (final lang in translatedCardLanguages) {
        final byRegion = <String, Set<String>>{};
        for (final card in cards) {
          byRegion
              .putIfAbsent(card.region, () => {})
              .add(translations[card.id]![lang]!.region);
        }
        for (final entry in byRegion.entries) {
          expect(entry.value, hasLength(1), reason: '${entry.key} $lang');
        }
        expect(
          byRegion.values.map((v) => v.single).toSet(),
          hasLength(byRegion.length),
          reason: 'distinct regions stay distinct in $lang',
        );
      }
    });

    test('rejects missing or empty translations', () {
      expect(
        () => parseCardTranslations('{}', cardIds: [1]),
        throwsA(isA<CardTranslationException>()),
      );
      expect(
        () => parseCardTranslations('not json', cardIds: [1]),
        throwsA(isA<CardTranslationException>()),
      );
      final raw = jsonDecode(source) as Map<String, dynamic>;
      (raw['5'] as Map<String, dynamic>)['de']['nazev'] = ' ';
      expect(
        () => parseCardTranslations(
          jsonEncode(raw),
          cardIds: cards.map((c) => c.id),
        ),
        throwsA(isA<CardTranslationException>()),
      );
    });
  });

  group('localized getters', () {
    final translations = parseCardTranslations(
      source,
      cardIds: cards.map((c) => c.id),
    );
    final localized = attachCardTranslations(cards, translations);
    final raw = jsonDecode(source) as Map<String, dynamic>;

    test('return Czech for cs, English for en, German for de', () {
      for (final card in localized) {
        expect(card.localizedName('cs'), card.name);
        expect(card.localizedSubtitle('cs'), card.caption);
        expect(card.localizedRegion('cs'), card.region);
        expect(card.localizedFact('cs'), card.fact);
        for (final lang in ['en', 'de']) {
          final t =
              (raw['${card.id}'] as Map<String, dynamic>)[lang]
                  as Map<String, dynamic>;
          expect(card.localizedName(lang), (t['nazev'] as String).trim());
          expect(card.localizedSubtitle(lang), (t['popisek'] as String).trim());
          expect(card.localizedRegion(lang), (t['kraj'] as String).trim());
          expect(card.localizedFact(lang), (t['zajimavost'] as String).trim());
        }
      }
    });

    test('fall back to Czech for unknown language codes', () {
      for (final card in localized) {
        for (final lang in ['fr', 'sk', '']) {
          expect(card.localizedName(lang), card.name);
          expect(card.localizedSubtitle(lang), card.caption);
          expect(card.localizedRegion(lang), card.region);
          expect(card.localizedFact(lang), card.fact);
        }
      }
    });

    test('cards without translations fall back to Czech', () {
      final card = cards.first;
      expect(card.translations, isEmpty);
      expect(card.localizedName('en'), card.name);
      expect(card.localizedFact('de'), card.fact);
    });

    test('known exonyms are used', () {
      final snezka = localized.firstWhere((c) => c.id == 74);
      expect(snezka.localizedName('de'), 'Schneekoppe');
      final karlstejn = localized.firstWhere((c) => c.id == 21);
      expect(karlstejn.localizedName('en'), 'Karlštejn Castle');
      expect(karlstejn.localizedName('de'), 'Burg Karlstein');
    });
  });
}
