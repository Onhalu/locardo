import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/data/card_parser.dart';
import 'package:locardo/data/map_parser.dart';

String _validCard(int id, {Map<String, Object?> overrides = const {}}) =>
    jsonEncode({
      'id': id,
      'nazev': 'Místo $id',
      'typ': 'prirodni',
      'zona': 1,
      'vyska': 1,
      'kraj': 'Plzeňský',
      'obrazek_url': 'https://example.com/$id.webp',
      ...overrides,
    });

String _dataset(List<String> cards) => '{"karty": [${cards.join(',')}]}';

void main() {
  group('karetni_vyslap_karty.json', () {
    final source = File('karetni_vyslap_karty.json').readAsStringSync();

    test('contains exactly 100 valid cards with unique ids', () {
      final parsed = parseCards(source);
      expect(parsed.cards, hasLength(100));
      expect(parsed.cards.map((c) => c.id).toSet(), hasLength(100));
    });

    test('every card has coordinates and its region exists on the map', () {
      final cards = parseCards(source).cards;
      final coordinates = parseCoordinates(
        File('assets/data/card_coordinates.json').readAsStringSync(),
      );
      final regions = parseRegions(
        File('assets/data/cz_regions.json').readAsStringSync(),
      );
      final regionZones = {for (final r in regions) r.name: r.zone};

      expect(regions, hasLength(14));
      for (final card in cards) {
        expect(
          coordinates,
          contains(card.id),
          reason: '${card.name} has no coordinates',
        );
        final p = coordinates[card.id]!;
        expect(p.lat, inInclusiveRange(48.5, 51.1), reason: card.name);
        expect(p.lon, inInclusiveRange(12.0, 18.9), reason: card.name);
        expect(regionZones, contains(card.region), reason: card.name);
        expect(
          regionZones[card.region],
          card.zone,
          reason: '${card.name}: zone does not match its region',
        );
      }
    });
  });

  group('parseCards validation', () {
    final ids = List.generate(3, (i) => i + 1);

    test('accepts a well-formed dataset', () {
      final parsed = parseCards(
        _dataset(ids.map(_validCard).toList()),
        expectedCount: 3,
      );
      expect(parsed.cards, hasLength(3));
      expect(parsed.warnings, isEmpty);
    });

    void expectError(List<String> cards, String fragment) {
      expect(
        () => parseCards(_dataset(cards), expectedCount: 3),
        throwsA(
          isA<CardDataException>().having(
            (e) => e.errors.join('\n'),
            'errors',
            contains(fragment),
          ),
        ),
      );
    }

    test(
      'wrong card count',
      () => expectError([_validCard(1)], 'Expected 3 cards'),
    );
    test(
      'duplicate id',
      () => expectError([
        _validCard(1),
        _validCard(1),
        _validCard(2),
      ], 'duplicate id'),
    );
    test(
      'invalid type',
      () => expectError([
        _validCard(1, overrides: {'typ': 'hrad'}),
        _validCard(2),
        _validCard(3),
      ], 'typ'),
    );
    test(
      'zone out of range',
      () => expectError([
        _validCard(1, overrides: {'zona': 5}),
        _validCard(2),
        _validCard(3),
      ], 'zona'),
    );
    test(
      'elevation out of range',
      () => expectError([
        _validCard(1, overrides: {'vyska': 0}),
        _validCard(2),
        _validCard(3),
      ], 'vyska'),
    );
    test(
      'missing name',
      () => expectError([
        _validCard(1, overrides: {'nazev': ''}),
        _validCard(2),
        _validCard(3),
      ], 'nazev'),
    );
    test(
      'missing region',
      () => expectError([
        _validCard(1, overrides: {'kraj': null}),
        _validCard(2),
        _validCard(3),
      ], 'kraj'),
    );
    test('malformed JSON', () => expectError(['{'], 'JSON'));

    test('missing image URL is only a warning', () {
      final parsed = parseCards(
        _dataset([
          _validCard(1, overrides: {'obrazek_url': null}),
          _validCard(2),
          _validCard(3),
        ]),
        expectedCount: 3,
      );
      expect(parsed.warnings.single, contains('obrazek_url'));
      expect(parsed.cards.first.imageUrl, isNull);
    });
  });

  test('all ARB files define the same keys', () {
    Set<String> keys(String locale) => (jsonDecode(
      File('lib/l10n/app_$locale.arb').readAsStringSync(),
    ) as Map<String, dynamic>).keys.where((k) => !k.startsWith('@')).toSet();
    final cs = keys('cs');
    expect(keys('de'), cs);
    expect(keys('en'), cs);
  });
}
