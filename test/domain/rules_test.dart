import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/domain/game_card.dart';
import 'package:locardo/domain/rules.dart';

List<Profile> row(List<(int, int)> profiles) => [
  for (final (z, v) in profiles) Profile(z, v),
];

void main() {
  group('isValidSequence – pairs', () {
    test('geographic stagnation is allowed', () {
      expect(isValidSequence(row([(2, 2), (2, 2)])), isTrue);
    });

    test('moving one zone east is allowed', () {
      expect(isValidSequence(row([(1, 1), (2, 1)])), isTrue);
    });

    test('geographic jumps are allowed', () {
      expect(isValidSequence(row([(1, 2), (4, 2)])), isTrue);
    });

    test('moving back west is forbidden', () {
      expect(isValidSequence(row([(3, 2), (2, 2)])), isFalse);
      expect(isValidSequence(row([(4, 1), (1, 1)])), isFalse);
    });

    test('elevation difference of one is allowed both ways', () {
      expect(isValidSequence(row([(1, 1), (1, 2)])), isTrue);
      expect(isValidSequence(row([(1, 3), (2, 2)])), isTrue);
    });

    test(
      'elevation difference of two is forbidden both ways (V1→V3, V3→V1)',
      () {
        expect(isValidSequence(row([(1, 1), (2, 3)])), isFalse);
        expect(isValidSequence(row([(1, 3), (2, 1)])), isFalse);
      },
    );

    test('both conditions must hold simultaneously', () {
      expect(isValidSequence(row([(3, 1), (2, 3)])), isFalse);
      expect(
        isValidSequence(row([(2, 1), (1, 2)])),
        isFalse,
        reason: 'zone fails',
      );
      expect(
        isValidSequence(row([(2, 1), (3, 3)])),
        isFalse,
        reason: 'elevation fails',
      );
    });
  });

  group('isValidSequence – triples', () {
    test('valid when both neighbouring pairs are valid', () {
      expect(isValidSequence(row([(1, 1), (2, 2), (4, 3)])), isTrue);
    });

    test('first pair invalid', () {
      expect(isValidSequence(row([(2, 1), (1, 1), (3, 1)])), isFalse);
    });

    test('second pair invalid', () {
      expect(isValidSequence(row([(1, 1), (2, 2), (1, 2)])), isFalse);
    });

    test('only neighbours are compared (V1 → V2 → V3 is valid)', () {
      expect(isValidSequence(row([(1, 1), (1, 2), (1, 3)])), isTrue);
    });
  });

  test('rejects rows shorter than two cards', () {
    expect(() => isValidSequence(row([(1, 1)])), throwsArgumentError);
  });

  test('violationCount counts every broken condition', () {
    expect(violationCount(row([(1, 1), (2, 2)])), 0);
    expect(violationCount(row([(3, 1), (2, 1)])), 1);
    expect(violationCount(row([(3, 1), (2, 3)])), 2);
    expect(violationCount(row([(3, 1), (2, 3), (1, 1)])), 4);
  });

  test('exhaustive count over the 12 profiles matches the specification', () {
    final profiles = [
      for (var z = 1; z <= 4; z++)
        for (var v = 1; v <= 3; v++) Profile(z, v),
    ];
    var validPairs = 0;
    var validTriples = 0;
    for (final a in profiles) {
      for (final b in profiles) {
        if (isValidSequence([a, b])) validPairs++;
        for (final c in profiles) {
          if (isValidSequence([a, b, c])) validTriples++;
        }
      }
    }
    expect(validPairs, 70); // 10 (Z) × 7 (V)
    expect(validTriples, 340); // 20 (Z) × 17 (V)
  });
}
