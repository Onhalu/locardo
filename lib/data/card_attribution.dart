import 'dart:convert';

/// Permanent Creative Commons / FAL deed URLs used on the credits screen.
const licenseDeedUrls = <String, String>{
  'CC BY-SA 4.0': 'https://creativecommons.org/licenses/by-sa/4.0/',
  'CC BY-SA 3.0': 'https://creativecommons.org/licenses/by-sa/3.0/',
  'CC BY-SA 3.0 cz': 'https://creativecommons.org/licenses/by-sa/3.0/cz/',
  'CC BY-SA 2.5': 'https://creativecommons.org/licenses/by-sa/2.5/',
  'CC BY-SA 2.0 de': 'https://creativecommons.org/licenses/by-sa/2.0/de/',
  'CC BY 4.0': 'https://creativecommons.org/licenses/by/4.0/',
  'CC BY 3.0': 'https://creativecommons.org/licenses/by/3.0/',
  'CC BY 2.5': 'https://creativecommons.org/licenses/by/2.5/',
  'CC BY 2.0': 'https://creativecommons.org/licenses/by/2.0/',
  'CC0': 'https://creativecommons.org/publicdomain/zero/1.0/',
  'FAL': 'https://artlibre.org/licence/lal/en/',
};

const defaultOwnAuthor = 'Limitless Dreams s.r.o.';

const cardAttributionsAsset = 'assets/data/card_attributions.json';

enum AttributionKind { own, thirdParty }

class CardAttribution {
  const CardAttribution({
    required this.id,
    required this.title,
    required this.kind,
    required this.license,
    this.author,
    this.authorUnconfirmed = false,
    this.sourceUrl,
    this.licenseUrl,
  });

  final int id;
  final String title;
  final AttributionKind kind;
  final String? author;
  final bool authorUnconfirmed;
  final String? sourceUrl;
  final String license;
  final String? licenseUrl;

  bool get isOwn => kind == AttributionKind.own;

  /// Holder shown after © for an own-work card. Most own photographs are by
  /// Limitless Dreams s.r.o.; a card may name a different author (e.g. #77).
  String get ownAuthor {
    final name = (author ?? '').trim();
    return name.isEmpty ? defaultOwnAuthor : name;
  }

  bool get isShareAlike =>
      license.startsWith('CC BY-SA') || license == 'FAL';

  bool get isCcBy => license.startsWith('CC BY ');

  bool get isCc0 => license == 'CC0';

  bool get isPublicDomain => license == 'PD';

  bool get needsLicenseLink =>
      licenseUrl != null && licenseUrl!.startsWith('https://');

  String sourceLabel({required String commons, required String wikipedia}) {
    final url = sourceUrl ?? '';
    if (url.contains('cs.wikipedia.org')) return wikipedia;
    return commons;
  }
}

class CardAttributionException implements Exception {
  CardAttributionException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Parses and validates `assets/data/card_attributions.json`.
List<CardAttribution> parseCardAttributions(String source) {
  final decoded = jsonDecode(source);
  if (decoded is! Map<String, dynamic> || decoded['cards'] is! List) {
    throw CardAttributionException('Attribution data must contain a cards list');
  }
  final cards = <CardAttribution>[];
  final seen = <int>{};
  for (final raw in decoded['cards'] as List) {
    if (raw is! Map) {
      throw CardAttributionException('Each attribution must be an object');
    }
    final map = Map<String, dynamic>.from(raw);
    final id = map['id'];
    final title = map['title'];
    final kindRaw = map['kind'];
    if (id is! int || title is! String || title.trim().isEmpty) {
      throw CardAttributionException('Attribution $id is missing a title');
    }
    if (!seen.add(id)) {
      throw CardAttributionException('Duplicate attribution id $id');
    }
    final kind = switch (kindRaw) {
      'own' => AttributionKind.own,
      'thirdParty' => AttributionKind.thirdParty,
      _ => throw CardAttributionException('Unknown kind for card $id'),
    };
    final license = map['license'] as String? ?? '';
    final licenseUrl = map['licenseUrl'] as String?;
    if (kind == AttributionKind.own) {
      if (license != 'own') {
        throw CardAttributionException('Own-work card $id must use license own');
      }
    } else {
      if (license.isEmpty) {
        throw CardAttributionException('Card $id is missing a license');
      }
      final expected = licenseDeedUrls[license];
      if (license != 'PD') {
        if (expected == null) {
          throw CardAttributionException('Card $id has unknown license $license');
        }
        if (licenseUrl != expected) {
          throw CardAttributionException(
            'Card $id license URL does not match $license',
          );
        }
      }
      final sourceUrl = map['sourceUrl'] as String?;
      if (sourceUrl == null ||
          !(sourceUrl.startsWith('https://commons.wikimedia.org/wiki/File:') ||
              sourceUrl.startsWith('https://cs.wikipedia.org/wiki/Soubor:'))) {
        throw CardAttributionException('Card $id has an invalid source URL');
      }
    }
    cards.add(
      CardAttribution(
        id: id,
        title: title.trim(),
        kind: kind,
        author: map['author'] as String?,
        authorUnconfirmed: map['authorUnconfirmed'] == true,
        sourceUrl: map['sourceUrl'] as String?,
        license: license,
        licenseUrl: licenseUrl,
      ),
    );
  }
  cards.sort((a, b) => a.id.compareTo(b.id));
  if (cards.length != 100 ||
      cards.first.id != 1 ||
      cards.last.id != 100 ||
      seen.length != 100) {
    throw CardAttributionException(
      'Expected attributions for cards 1..100, got ${cards.length}',
    );
  }
  for (var i = 0; i < 100; i++) {
    if (cards[i].id != i + 1) {
      throw CardAttributionException('Missing attribution for card ${i + 1}');
    }
  }
  return cards;
}

/// Plain-text attribution used by tests and as a fallback summary.
String formatCardAttribution(
  CardAttribution card, {
  required String languageCode,
  required String commonsContributor,
}) {
  final id = '#${card.id}';
  if (card.isOwn) {
    final owner = card.ownAuthor;
    return switch (languageCode) {
      'en' => '$id · ${card.title} — original photograph © $owner',
      'de' => '$id · ${card.title} — eigenes Foto © $owner',
      _ => '$id · ${card.title} — vlastní fotografie © $owner',
    };
  }

  final author = card.authorUnconfirmed || (card.author ?? '').trim().isEmpty
      ? commonsContributor
      : card.author!;
  final source = card.sourceLabel(
    commons: 'Wikimedia Commons',
    wikipedia: languageCode == 'cs' ? 'Wikipedie' : 'Wikipedia',
  );
  final photo = switch (languageCode) {
    'en' => 'photo',
    'de' => 'Foto',
    _ => 'foto',
  };
  final licenseWord = switch (languageCode) {
    'en' => 'license',
    'de' => 'Lizenz',
    _ => 'licence',
  };

  if (card.isShareAlike) {
    final adapted = switch (languageCode) {
      'en' =>
        'Adapted (stylization, Nano Banana 3), shared under ${card.license}.',
      'de' =>
        'Bearbeitet (Stilisierung, Nano Banana 3), weitergegeben unter ${card.license}.',
      _ =>
        'Upraveno (stylizace, Nano Banana 3), šířeno pod ${card.license}.',
    };
    return '$id · ${card.title} — $photo: $author, $source, $licenseWord ${card.license}. $adapted';
  }
  if (card.isCcBy) {
    final adapted = switch (languageCode) {
      'en' => 'Adapted (stylization, Nano Banana 3).',
      'de' => 'Bearbeitet (Stilisierung, Nano Banana 3).',
      _ => 'Upraveno (stylizace, Nano Banana 3).',
    };
    return '$id · ${card.title} — $photo: $author, $source, $licenseWord ${card.license}. $adapted';
  }
  if (card.isCc0) {
    return '$id · ${card.title} — $photo: $author, $source, CC0.';
  }
  final pd = switch (languageCode) {
    'en' => 'Public domain',
    'de' => 'Gemeinfrei',
    _ => 'Volné dílo',
  };
  return '$id · ${card.title} — $photo: $author, $source, $pd.';
}
