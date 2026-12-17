import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/core/game_config.dart';
import 'package:locardo/data/card_parser.dart';
import 'package:locardo/domain/challenge_generator.dart';
import 'package:locardo/domain/game_card.dart';
import 'package:locardo/domain/rules.dart';

void main() {
  final cards = parseCards(File('karetni_vyslap_karty.json').readAsStringSync())
      .cards;
  const simulations = 10000;

  ChallengeGenerator generator(
    int seed, [
    GameConfig config = const GameConfig(),
  ]) => ChallengeGenerator(cards: cards, config: config, random: Random(seed));

  test('difficulty: below 10 points always two cards', () {
    final g = generator(1);
    for (var score = 0; score < 10; score++) {
      for (var i = 0; i < 50; i++) {
        expect(g.cardCountForScore(score), 2);
      }
    }
  });

  test('difficulty: from 10 points roughly half are three-card challenges', () {
    final g = generator(2);
    var three = 0;
    for (var i = 0; i < simulations; i++) {
      if (g.next(10 + i % 50).cards.length == 3) three++;
      if (i % 100 == 99) g.reset();
    }
    expect(three / simulations, closeTo(0.5, 0.03));
  });

  for (final (label, score) in [('two-card', 0), ('three-card', 10)]) {
    test('$label: $simulations challenges are balanced and well-formed', () {
      final config = GameConfig(threeCardShare: score == 0 ? 0.5 : 1);
      final g = generator(score + 7, config);
      var valid = 0;
      var subtle = 0;
      var invalid = 0;
      for (var i = 0; i < simulations; i++) {
        if (i % 100 == 0) g.reset();
        final c = g.next(score);
        expect(c.cards.length, score == 0 ? 2 : 3);
        expect(
          c.cards.toSet().length,
          c.cards.length,
          reason: 'duplicate card',
        );
        expect(c.isValid, isValidSequence(c.cards), reason: 'expected answer');
        if (c.isValid) {
          valid++;
        } else {
          invalid++;
          if (violationCount(c.cards) == 1) subtle++;
        }
      }
      expect(valid / simulations, closeTo(0.5, 0.03));
      expect(subtle / invalid, closeTo(0.7, 0.04));
    });
  }

  test('no challenge repeats within a session', () {
    final g = generator(3);
    for (var session = 0; session < 20; session++) {
      g.reset();
      final seen = <String>{};
      for (var i = 0; i < 150; i++) {
        final c = g.next(i);
        expect(seen.add(c.key), isTrue, reason: 'repeated ${c.key}');
      }
    }
  });

  test('expected answers never run longer than maxSameAnswerRun', () {
    const config = GameConfig(maxSameAnswerRun: 4);
    final g = generator(4, config);
    var run = 0;
    bool? last;
    for (var i = 0; i < simulations; i++) {
      final c = g.next(i % 30);
      run = c.isValid == last ? run + 1 : 1;
      last = c.isValid;
      expect(run, lessThanOrEqualTo(config.maxSameAnswerRun));
    }
  });

  test('cards from the previous challenge are not shown again right away', () {
    final g = generator(5);
    var previous = <GameCard>{};
    var repeats = 0;
    for (var i = 0; i < 2000; i++) {
      final c = g.next(i % 30);
      repeats += c.cards.where(previous.contains).length;
      previous = c.cards.toSet();
    }
    expect(repeats, 0);
  });

  test('every card is used over a long session', () {
    final g = generator(6);
    final used = <int>{};
    for (var i = 0; i < 2000; i++) {
      used.addAll(g.next(i % 30).cards.map((c) => c.id));
    }
    expect(used.length, cards.length);
  });
}
