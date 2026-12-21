import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/game/game_controller.dart';
import 'package:locardo/features/game/game_screen.dart';
import 'package:locardo/features/map/cz_map.dart';

import '../support/pump_app.dart';

Future<void> _answerWrong(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(GameScreen)),
  );
  final state = container.read(gameControllerProvider);
  final key = state.challenge.isValid ? 'answer-no' : 'answer-yes';
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a run starts with two filled green hearts', (tester) async {
    await pumpLocardo(tester, openGame: true);
    expect(find.byKey(const Key('lives-hearts')), findsOneWidget);
    expect(find.byKey(const Key('life-heart-filled-0')), findsOneWidget);
    expect(find.byKey(const Key('life-heart-filled-1')), findsOneWidget);
    expect(find.byKey(const Key('life-heart-empty-0')), findsNothing);
  });

  testWidgets('first wrong answer leaves one life and the run continues', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _answerWrong(tester);

    expect(find.text('Konec hry'), findsNothing);
    expect(find.textContaining('zbývá'), findsOneWidget);
    expect(find.text('Další'), findsOneWidget);
    expect(find.text('Zobrazit výsledek'), findsNothing);
    expect(find.byType(CzMap), findsOneWidget);
    expect(find.byKey(const Key('life-heart-filled-0')), findsOneWidget);
    expect(find.byKey(const Key('life-heart-empty-1')), findsOneWidget);
    expect(find.text('Série: 0'), findsOneWidget);

    await tester.tap(find.text('Další'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('answer-yes')), findsOneWidget);
    expect(find.byKey(const Key('life-heart-filled-0')), findsOneWidget);
    expect(find.byKey(const Key('life-heart-empty-1')), findsOneWidget);
  });

  testWidgets(
    'second wrong answer ends the run and replay restores two lives',
    (tester) async {
      await pumpLocardo(tester, openGame: true);
      await _answerWrong(tester);
      await tester.tap(find.text('Další'));
      await tester.pumpAndSettle();
      await _answerWrong(tester);

      expect(find.text('Chyba – série končí'), findsOneWidget);
      expect(find.text('Zobrazit výsledek'), findsOneWidget);
      expect(find.byKey(const Key('life-heart-empty-0')), findsOneWidget);
      expect(find.byKey(const Key('life-heart-empty-1')), findsOneWidget);

      await tester.tap(find.text('Zobrazit výsledek'));
      await tester.pumpAndSettle();
      expect(find.text('Konec hry'), findsOneWidget);

      await tester.tap(find.text('Hrát znovu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Přeskočit a hrát znovu'));
      await tester.pumpAndSettle();

      expect(find.text('Série: 0'), findsOneWidget);
      expect(find.byKey(const Key('life-heart-filled-0')), findsOneWidget);
      expect(find.byKey(const Key('life-heart-filled-1')), findsOneWidget);
    },
  );

  testWidgets('hearts sit in the bottom-right without covering answers', (
    tester,
  ) async {
    const size = Size(390, 740);
    await pumpLocardo(tester, size: size, openGame: true);

    final hearts = tester.getRect(find.byKey(const Key('lives-hearts')));
    final yes = tester.getRect(find.byKey(const Key('answer-yes')));
    final no = tester.getRect(find.byKey(const Key('answer-no')));
    expect(hearts.right, lessThanOrEqualTo(size.width + 0.5));
    expect(hearts.bottom, lessThanOrEqualTo(size.height + 0.5));
    expect(hearts.overlaps(yes), isFalse);
    expect(hearts.overlaps(no), isFalse);
    expect(hearts.center.dx, greaterThan(size.width / 2));
  });
}
