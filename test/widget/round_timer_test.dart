import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/game/game_controller.dart';
import 'package:locardo/features/game/game_screen.dart';

import '../support/pump_app.dart';

Future<void> _answerCorrectly(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(GameScreen)),
  );
  final state = container.read(gameControllerProvider);
  final key = state.challenge.isValid ? 'answer-yes' : 'answer-no';
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> _reachStreak(WidgetTester tester, int streak) async {
  for (var i = 0; i < streak; i++) {
    await _answerCorrectly(tester);
    expect(find.text('Další'), findsOneWidget);
    await tester.tap(find.text('Další'));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('streak below 5 shows no round timer', (tester) async {
    await pumpLocardo(tester, openGame: true);
    expect(find.byKey(const Key('round-timer')), findsNothing);

    await _reachStreak(tester, 4);
    expect(find.text('Série: 4'), findsOneWidget);
    expect(find.byKey(const Key('round-timer')), findsNothing);
  });

  testWidgets('streak of 5 starts a 15-second timer that pauses on answer', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _reachStreak(tester, 5);

    expect(find.text('Série: 5'), findsOneWidget);
    expect(find.byKey(const Key('round-timer')), findsOneWidget);
    expect(find.text('0:15'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('0:12'), findsOneWidget);

    await _answerCorrectly(tester);
    expect(find.text('0:12'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('0:12'), findsOneWidget);

    await tester.tap(find.text('Další'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('round-timer')), findsOneWidget);
    expect(find.text('0:15'), findsOneWidget);
  });

  testWidgets('first timeout costs one life and keeps the run going', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _reachStreak(tester, 5);
    expect(find.byKey(const Key('round-timer')), findsOneWidget);
    expect(find.byKey(const Key('life-heart-filled-0')), findsOneWidget);
    expect(find.byKey(const Key('life-heart-filled-1')), findsOneWidget);

    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();

    expect(find.text('Konec hry'), findsNothing);
    expect(find.text('Vypršel čas – zbývá ještě život'), findsOneWidget);
    expect(find.text('Další'), findsOneWidget);
    expect(find.byKey(const Key('life-heart-filled-0')), findsOneWidget);
    expect(find.byKey(const Key('life-heart-empty-1')), findsOneWidget);
    expect(find.text('Mapa posuzovaných míst'), findsOneWidget);

    await tester.tap(find.text('Další'));
    await tester.pumpAndSettle();
    expect(find.text('Série: 5'), findsOneWidget);
    expect(find.byKey(const Key('round-timer')), findsOneWidget);
    expect(find.text('0:15'), findsOneWidget);
  });

  testWidgets('second timeout ends the run with a localized time-up message', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _reachStreak(tester, 5);

    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Další'));
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();

    expect(find.text('Konec hry'), findsOneWidget);
    expect(find.text('Vypršel čas'), findsOneWidget);
    expect(find.byKey(const Key('round-timer')), findsNothing);
  });

  testWidgets('leaving the game disposes the countdown', (tester) async {
    await pumpLocardo(tester, openGame: true);
    await _reachStreak(tester, 5);
    expect(find.byKey(const Key('round-timer')), findsOneWidget);

    await tester.tap(find.byKey(const Key('game-home')));
    await tester.pumpAndSettle();
    expect(find.text('Hrát'), findsOneWidget);

    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    expect(find.text('Hrát'), findsOneWidget);
    expect(find.text('Konec hry'), findsNothing);
  });
}
