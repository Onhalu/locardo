import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/game/game_controller.dart';
import 'package:locardo/features/game/game_screen.dart';
import 'package:locardo/shared/widgets/locardo_button.dart';

import '../support/pump_app.dart';

Future<void> _loseFirstRound(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(GameScreen)),
  );
  final state = container.read(gameControllerProvider);
  final wrong = state.challenge.isValid ? 'answer-no' : 'answer-yes';
  await tester.tap(find.byKey(Key(wrong)));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Zobrazit výsledek'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('game over shows GDPR email capture and share actions', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);

    expect(find.text('Konec hry'), findsOneWidget);
    expect(
      find.text('Poznej místa na výzvě – tvoje první turistická výzva zdarma'),
      findsOneWidget,
    );
    expect(find.text('Zadej e-mail'), findsOneWidget);
    expect(find.byKey(const Key('email-gdpr-checkbox')), findsOneWidget);
    expect(find.text('Zásady ochrany osobních údajů'), findsOneWidget);
    expect(find.text('Sdílet výsledek'), findsOneWidget);
    expect(find.text('Stáhnout obrázek'), findsOneWidget);
    expect(find.text('Kopírovat výsledek'), findsOneWidget);
    expect(find.text('Facebook'), findsOneWidget);
    expect(find.text('X'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Sdílet výsledek')).dy,
      lessThan(
        tester
            .getTopLeft(
              find.text(
                'Poznej místa na výzvě – tvoje první turistická výzva zdarma',
              ),
            )
            .dy,
      ),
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
          .widget<LocardoButton>(find.byKey(const Key('email-subscribe-submit')))
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const Key('email-gdpr-checkbox')));
    await tester.pump();
    expect(
      tester
          .widget<LocardoButton>(find.byKey(const Key('email-subscribe-submit')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('email submit stays disabled for an invalid address', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);

    await tester.enterText(
      find.byKey(const Key('email-subscribe-field')),
      'spatne',
    );
    await tester.tap(find.byKey(const Key('email-gdpr-checkbox')));
    await tester.pump();
    expect(
      tester
          .widget<LocardoButton>(find.byKey(const Key('email-subscribe-submit')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('configured subscribe shows the Czech confirmation', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);

    await tester.enterText(
      find.byKey(const Key('email-subscribe-field')),
      'hrac@example.cz',
    );
    await tester.tap(find.byKey(const Key('email-gdpr-checkbox')));
    await tester.pump();
    expect(
      tester
          .widget<LocardoButton>(find.byKey(const Key('email-subscribe-submit')))
          .onPressed,
      isNotNull,
    );
    await tester.ensureVisible(find.byKey(const Key('email-subscribe-submit')));
    await tester.tap(find.byKey(const Key('email-subscribe-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('email-subscribe-success')), findsOneWidget);
    expect(
      find.text('Hotovo! Mrkni do e-mailu a potvrď přihlášení.'),
      findsOneWidget,
    );
  });

  testWidgets('copy result shows a confirmation snackbar', (tester) async {
    await pumpLocardo(tester, openGame: true);
    await _loseFirstRound(tester);
    await tester.ensureVisible(find.byKey(const Key('share-copy')));
    await tester.tap(find.byKey(const Key('share-copy')));
    await tester.pumpAndSettle();
    expect(find.text('Výsledek je zkopírovaný ve schránce.'), findsOneWidget);
  });
}
