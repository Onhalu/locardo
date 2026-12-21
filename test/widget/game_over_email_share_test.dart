import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/game/game_controller.dart';
import 'package:locardo/features/game/game_over_view.dart';
import 'package:locardo/features/game/game_screen.dart';
import 'package:locardo/shared/widgets/locardo_button.dart';

import '../support/pump_app.dart';

Future<void> _loseRound(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(GameScreen)),
  );
  final state = container.read(gameControllerProvider);
  final wrong = state.challenge.isValid ? 'answer-no' : 'answer-yes';
  await tester.tap(find.byKey(Key(wrong)));
  await tester.pumpAndSettle();
}

Future<void> _loseFirstRound(WidgetTester tester) async {
  await _loseRound(tester);
  await tester.tap(find.text('Další'));
  await tester.pumpAndSettle();
  await _loseRound(tester);
  await tester.tap(find.text('Zobrazit výsledek'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('game over stays compact until share or leave is tapped', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);

    expect(find.text('Konec hry'), findsOneWidget);
    expect(find.text('Sdílet výsledek'), findsOneWidget);
    expect(find.text('Hrát znovu'), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('Facebook'), findsNothing);
    expect(find.text('Stáhnout obrázek'), findsNothing);
    expect(find.text('Kopírovat výsledek'), findsNothing);
    expect(find.text('X'), findsNothing);
    expect(
      find.text('Poznej místa na výzvě – tvoje první turistická výzva zdarma'),
      findsNothing,
    );
    expect(find.byKey(const Key('email-subscribe-card')), findsNothing);
  });

  testWidgets('share options expand and collapse inside the game over card', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);

    await tester.tap(find.byKey(const Key('share-result')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('share-options')), findsOneWidget);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('Stáhnout obrázek'), findsOneWidget);
    expect(find.text('Kopírovat výsledek'), findsOneWidget);
    expect(find.text('X'), findsNothing);

    await tester.tap(find.byKey(const Key('share-result')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('share-options')), findsNothing);
    expect(find.text('Facebook'), findsNothing);
  });

  testWidgets('play again opens the email form in the same card width', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);

    final gameOverWidth = tester
        .getSize(find.byKey(const Key('game-over-card')))
        .width;
    expect(gameOverWidth, lessThanOrEqualTo(gameOverCardMaxWidth + 0.5));

    await tester.tap(find.byKey(const Key('game-over-play-again')));
    await tester.pumpAndSettle();

    expect(find.text('Konec hry'), findsNothing);
    expect(
      find.text('Poznej místa na výzvě – tvoje první turistická výzva zdarma'),
      findsOneWidget,
    );
    expect(find.text('Zadej e-mail'), findsOneWidget);
    expect(find.byKey(const Key('email-gdpr-checkbox')), findsOneWidget);
    expect(find.text('Zásady ochrany osobních údajů'), findsOneWidget);
    expect(find.text('Přeskočit a hrát znovu'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('game-over-card'))).width,
      closeTo(gameOverWidth, 0.5),
    );

    final submit = tester.widget<LocardoButton>(
      find.byKey(const Key('email-subscribe-submit')),
    );
    expect(submit.onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('email-subscribe-field')),
      'hrac@example.cz',
    );
    await tester.pump();
    expect(
      tester
          .widget<LocardoButton>(
            find.byKey(const Key('email-subscribe-submit')),
          )
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const Key('email-gdpr-checkbox')));
    await tester.pump();
    expect(
      tester
          .widget<LocardoButton>(
            find.byKey(const Key('email-subscribe-submit')),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('skip from the email form continues to the chosen action', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);

    await tester.tap(find.byKey(const Key('game-over-play-again')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('email-subscribe-skip')));
    await tester.pumpAndSettle();
    expect(find.text('Série: 0'), findsOneWidget);
    expect(find.text('Konec hry'), findsNothing);
  });

  testWidgets('menu opens the email form and skip returns to the menu', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);

    await tester.tap(find.byKey(const Key('game-over-menu')));
    await tester.pumpAndSettle();
    expect(find.text('Přeskočit a jít do menu'), findsOneWidget);
    await tester.tap(find.byKey(const Key('email-subscribe-skip')));
    await tester.pumpAndSettle();
    expect(find.text('Hrát'), findsOneWidget);
  });

  testWidgets('email submit stays disabled for an invalid address', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);
    await tester.tap(find.byKey(const Key('game-over-play-again')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('email-subscribe-field')),
      'spatne',
    );
    await tester.tap(find.byKey(const Key('email-gdpr-checkbox')));
    await tester.pump();
    expect(
      tester
          .widget<LocardoButton>(
            find.byKey(const Key('email-subscribe-submit')),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('configured subscribe shows confirmation and continue', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);
    await tester.tap(find.byKey(const Key('game-over-play-again')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('email-subscribe-field')),
      'hrac@example.cz',
    );
    await tester.tap(find.byKey(const Key('email-gdpr-checkbox')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('email-subscribe-submit')));
    await tester.tap(find.byKey(const Key('email-subscribe-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('email-subscribe-success')), findsOneWidget);
    expect(
      find.text('Hotovo! Mrkni do e-mailu a potvrď přihlášení.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('email-subscribe-continue')), findsOneWidget);
    await tester.tap(find.byKey(const Key('email-subscribe-continue')));
    await tester.pumpAndSettle();
    expect(find.text('Série: 0'), findsOneWidget);
  });

  testWidgets('copy result shows a confirmation snackbar', (tester) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);
    await tester.tap(find.byKey(const Key('share-result')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('share-copy')));
    await tester.pumpAndSettle();
    expect(find.text('Výsledek je zkopírovaný ve schránce.'), findsOneWidget);
  });
}
