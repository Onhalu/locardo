import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/game/flip_card.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('desktop 2-card round uses large cards', (tester) async {
    await pumpLocardo(
      tester,
      size: const Size(1280, 800),
      openGame: true,
    );
    expect(find.byType(FlipCard), findsNWidgets(2));
    final card = tester.getSize(find.byKey(const Key('game-card-1')));
    expect(card.width, greaterThanOrEqualTo(260));
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop 3-card round uses large cards and stays on screen', (
    tester,
  ) async {
    await pumpLocardo(
      tester,
      size: const Size(1280, 800),
      config: threeCardConfig,
      openGame: true,
    );
    expect(find.byType(FlipCard), findsNWidgets(3));
    final card = tester.getSize(find.byKey(const Key('game-card-1')));
    expect(card.width, greaterThanOrEqualTo(160));
    final answers = tester.getRect(find.byKey(const Key('answer-yes')));
    expect(answers.bottom, lessThanOrEqualTo(800.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone 390x740 layout stays overflow-free', (tester) async {
    await pumpLocardo(
      tester,
      size: const Size(390, 740),
      openGame: true,
    );
    expect(find.byType(FlipCard), findsNWidgets(2));
    final answers = tester.getRect(find.byKey(const Key('answer-yes')));
    expect(answers.bottom, lessThanOrEqualTo(740.5));
    expect(tester.takeException(), isNull);
  });
}
