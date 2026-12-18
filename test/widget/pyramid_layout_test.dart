import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/game/flip_card.dart';

import '../support/pump_app.dart';

void main() {
  const sizes = [Size(360, 740), Size(390, 740), Size(1280, 800)];

  for (final size in sizes) {
    testWidgets('3 cards form a pyramid at ${size.width.toInt()}', (
      tester,
    ) async {
      await pumpLocardo(
        tester,
        size: size,
        config: threeCardConfig,
        openGame: true,
      );

      expect(find.byType(FlipCard), findsNWidgets(3));
      expect(find.text('Je prostřední lokace správně?'), findsOneWidget);
      expect(find.text('1 → 2'), findsOneWidget);
      expect(find.text('2 → 3'), findsOneWidget);

      final first = tester.getRect(find.byKey(const Key('game-card-1')));
      final second = tester.getRect(find.byKey(const Key('game-card-2')));
      final third = tester.getRect(find.byKey(const Key('game-card-3')));
      expect(first.top, closeTo(third.top, 1));
      expect(second.top, greaterThan(first.bottom - 40));
      final midpoint = (first.center.dx + third.center.dx) / 2;
      expect(second.center.dx, closeTo(midpoint, 1.5));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('2 cards sit side by side with the pair question', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    expect(find.byType(FlipCard), findsNWidgets(2));
    expect(find.text('Jsou lokace seřazené správně?'), findsOneWidget);
    expect(find.text('1 → 2'), findsOneWidget);
    final first = tester.getRect(find.byKey(const Key('game-card-1')));
    final second = tester.getRect(find.byKey(const Key('game-card-2')));
    expect(second.center.dx, greaterThan(first.center.dx));
    expect(first.top, closeTo(second.top, 1));
  });

  testWidgets('German three-card question', (tester) async {
    await pumpLocardo(
      tester,
      config: threeCardConfig,
      languageCode: 'de',
      openGame: true,
    );
    expect(find.text('Ist der mittlere Ort richtig?'), findsOneWidget);
  });

  testWidgets('English two-card question', (tester) async {
    await pumpLocardo(tester, languageCode: 'en', openGame: true);
    expect(find.text('Are the locations ordered correctly?'), findsOneWidget);
  });
}
