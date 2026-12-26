import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/data/card_attribution.dart';
import 'package:locardo/data/card_parser.dart';

void main() {
  final catalog = parseCards(
    File('karetni_vyslap_karty.json').readAsStringSync(),
  ).cards;
  final titles = {for (final card in catalog) card.id: card.name};
  final attributions = parseCardAttributions(
    File(cardAttributionsAsset).readAsStringSync(),
  );

  test('attributions cover cards 1..100 with catalog titles', () {
    expect(attributions, hasLength(100));
    expect(attributions.map((c) => c.id).toList(), List.generate(100, (i) => i + 1));
    for (final card in attributions) {
      expect(card.title, titles[card.id], reason: 'card ${card.id}');
      expect(card.title, isNotEmpty);
    }
  });

  test('CC, FAL and CC0 entries have the official deed URLs', () {
    for (final card in attributions.where((c) => !c.isOwn && !c.isPublicDomain)) {
      expect(licenseDeedUrls[card.license], card.licenseUrl, reason: card.title);
      expect(card.licenseUrl, startsWith('https://'));
      expect(card.sourceUrl, isNotNull);
    }
  });

  test('CC BY-SA and FAL attributions include ShareAlike wording', () {
    const contributors = {
      'cs': 'autor z Wikimedia Commons',
      'en': 'Wikimedia Commons contributor',
      'de': 'Beitragender auf Wikimedia Commons',
    };
    const shareAlike = {
      'cs': 'šířeno pod',
      'en': 'shared under',
      'de': 'weitergegeben unter',
    };
    for (final locale in ['cs', 'en', 'de']) {
      for (final card in attributions.where((c) => c.isShareAlike)) {
        final text = formatCardAttribution(
          card,
          languageCode: locale,
          commonsContributor: contributors[locale]!,
        );
        expect(text, contains(shareAlike[locale]!), reason: '${card.id} $locale');
        expect(text, contains(card.license));
        expect(text, isNot(contains('GFDL')));
      }
    }
  });

  test('special-case cards keep the cleaned attribution data', () {
    CardAttribution byId(int id) => attributions.firstWhere((c) => c.id == id);

    expect(byId(3).author, 'Glasbakje64');
    expect(byId(3).sourceUrl, contains('Skipiste_Bedrichov_2006.jpg'));
    expect(byId(7).title, 'Boubínský prales');
    expect(byId(19).title, 'Hrad Hasištejn');
    expect(byId(20).sourceUrl, contains('Bečvou15.JPG'));
    expect(byId(36).license, 'CC BY-SA 3.0');
    expect(byId(36).authorUnconfirmed, isFalse);
    expect(byId(36).author, 'Tuten');
    expect(
      byId(36).sourceUrl,
      'https://commons.wikimedia.org/wiki/File:Statue_of_elephant_on_the_top_of_mountain_Kralicky_Sneznik.jpg',
    );
    expect(byId(53).title, 'Přečerpávací elektrárna Dlouhé stráně');
    expect(byId(53).author, 'Karel Beneš (karelbenes.cz)');
    expect(byId(53).license, 'CC BY 2.5');
    expect(byId(76).author, 'Vlach Pavel');
    expect(byId(77).isOwn, isTrue);
    expect(byId(77).author, 'Ondřej Haluza');
    expect(byId(77).license, 'own');
    expect(byId(77).sourceUrl, isNull);
    expect(byId(77).licenseUrl, isNull);
    expect(
      formatCardAttribution(
        byId(77),
        languageCode: 'cs',
        commonsContributor: 'autor z Wikimedia Commons',
      ),
      '#77 · Špindlerův Mlýn — vlastní fotografie © Ondřej Haluza',
    );
    expect(byId(5).ownAuthor, 'Limitless Dreams s.r.o.');
    expect(byId(5).isOwn, isTrue);
    expect(byId(5).title, 'Blaník');
    expect(byId(99).title, 'Zvonička Pustevny');
  });

  test('JSON does not keep temporary error markers or GFDL as author', () {
    final raw = File(cardAttributionsAsset).readAsStringSync();
    expect(raw, isNot(contains('chyba')));
    expect(raw, isNot(contains('spatne')));
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    for (final card in decoded['cards'] as List) {
      expect((card as Map)['author'], isNot('GFDL'));
    }
  });

  test('web/NOTICES.txt is present for Flutter web distribution', () {
    final notices = File('web/NOTICES.txt');
    expect(notices.existsSync(), isTrue);
    final text = notices.readAsStringSync();
    expect(text, contains('Flutter SDK'));
    expect(text, contains('Redistribution and use in source and binary forms'));
    expect(text, contains('MIT License'));
    expect(text, contains('Apache License'));
    expect(text, contains('material_ui'));
  });
}
