// Validates the card data and prints how many ordered pairs and triples are
// correct according to the game rules (acceptance criterion in the spec).
//
// Usage: dart run tool/validate_cards.dart
import 'dart:io';

import 'package:locardo/data/card_parser.dart';
import 'package:locardo/data/map_parser.dart';
import 'package:locardo/domain/game_card.dart';
import 'package:locardo/domain/rules.dart';

void main() {
  final ParsedCards parsed;
  try {
    parsed = parseCards(File('karetni_vyslap_karty.json').readAsStringSync());
  } on CardDataException catch (e) {
    stderr.writeln(e);
    exit(1);
  }
  final cards = parsed.cards;
  final coordinates = parseCoordinates(
    File('assets/data/card_coordinates.json').readAsStringSync(),
  );

  final errors = [
    for (final card in cards)
      if (!coordinates.containsKey(card.id))
        'Card ${card.id}: missing coordinates.',
  ];
  final missingImages = [
    for (final card in cards)
      if (!File(card.assetPath).existsSync()) card.id,
  ];

  stdout.writeln('Cards: ${cards.length} (data version ${parsed.dataVersion})');
  for (final warning in parsed.warnings) {
    stdout.writeln('Warning: $warning');
  }
  stdout.writeln(
    missingImages.isEmpty
        ? 'Local images: all present.'
        : 'Local images missing for ${missingImages.length} cards '
              '(run dart run tool/fetch_card_images.dart).',
  );

  final profiles = <Profile, int>{};
  for (final card in cards) {
    profiles[card.profile] = (profiles[card.profile] ?? 0) + 1;
  }
  stdout.writeln('\nCards per profile:');
  for (var z = 1; z <= 4; z++) {
    stdout.writeln(
      '  Z$z: ${[for (var v = 1; v <= 3; v++) 'V$v=${profiles[Profile(z, v)] ?? 0}'].join('  ')}',
    );
  }

  var pairs = 0, validPairs = 0, triples = 0, validTriples = 0;
  for (final a in cards) {
    for (final b in cards) {
      if (identical(a, b)) continue;
      pairs++;
      final abValid = isValidSequence([a, b]);
      if (abValid) validPairs++;
      for (final c in cards) {
        if (identical(c, a) || identical(c, b)) continue;
        triples++;
        if (abValid && isValidSequence([b, c])) validTriples++;
      }
    }
  }
  String share(int part, int total) =>
      '${(100 * part / total).toStringAsFixed(1)} %';
  stdout
    ..writeln(
      '\nOrdered pairs:   $validPairs correct / ${pairs - validPairs} wrong '
      'of $pairs (${share(validPairs, pairs)} correct)',
    )
    ..writeln(
      'Ordered triples: $validTriples correct / ${triples - validTriples} wrong '
      'of $triples (${share(validTriples, triples)} correct)',
    );

  if (errors.isNotEmpty) {
    stderr.writeln('\n${errors.join('\n')}');
    exit(1);
  }
}
