import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('credits screen lists 100 cards and hides software licenses', (
    tester,
  ) async {
    await pumpLocardo(tester, size: const Size(1280, 800));
    await tester.tap(find.text('O hře'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('about-credits-link')));
    await tester.pumpAndSettle();

    expect(find.text('Zdroje a licence'), findsWidgets);
    expect(find.byKey(const Key('credits-intro')), findsOneWidget);
    expect(find.textContaining('Nano Banana 3'), findsWidgets);
    expect(find.textContaining('CC BY-SA'), findsWidgets);
    expect(find.text('Licence použitého softwaru'), findsNothing);
    expect(find.text('Licence použitých softwarů'), findsNothing);
    expect(find.byKey(const Key('credits-notices-link')), findsOneWidget);
    expect(
      find.text('Licence softwaru třetích stran: NOTICES.txt'),
      findsOneWidget,
    );

    for (var id = 1; id <= 100; id++) {
      expect(
        find.byKey(Key('card-credit-$id'), skipOffstage: false),
        findsOneWidget,
        reason: 'missing credit tile #$id',
      );
    }

    expect(find.byKey(const Key('card-credit-5')), findsOneWidget);
    expect(
      find.textContaining('vlastní fotografie © Limitless Dreams s.r.o.'),
      findsWidgets,
    );

    await tester.enterText(find.byKey(const Key('credits-search')), 'Blaník');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('card-credit-5')), findsOneWidget);
    expect(
      find.byKey(const Key('card-credit-1'), skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('about screen shows author, tools, credits and Vyšlápni.cz', (
    tester,
  ) async {
    await pumpLocardo(tester, size: const Size(1280, 800));
    await tester.tap(find.text('O hře'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ondřej Haluza'), findsOneWidget);
    expect(
      find.text(
        'Locardo vzniklo pomocí nástrojů Grok Bot (Grok 4.7), Flutter a Nano Banana 3 jako zkouška připravované deskové hry.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Grok Bot'), findsOneWidget);
    expect(find.textContaining('Nano Banana 3'), findsOneWidget);
    expect(find.textContaining('Flutter'), findsOneWidget);
    expect(find.byKey(const Key('about-credits-link')), findsOneWidget);
    expect(find.byKey(const Key('about-vyslapni-link')), findsOneWidget);
    expect(find.textContaining('Vyšlápni.cz'), findsWidgets);
    expect(find.textContaining('https://www.vyslapni.cz/'), findsNothing);

    await tester.tap(find.byKey(const Key('about-credits-link')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('credits-search')), findsOneWidget);
    expect(find.byKey(const Key('credits-notices-link')), findsOneWidget);
  });

  testWidgets('English credits and about screens use localized copy', (
    tester,
  ) async {
    await pumpLocardo(tester, size: const Size(1280, 800), languageCode: 'en');
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ondřej Haluza'), findsOneWidget);
    expect(
      find.text(
        'Locardo was built with Grok Bot (Grok 4.7), Flutter, and Nano Banana 3 as a test of an upcoming board game.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Grok Bot'), findsOneWidget);
    await tester.tap(find.byKey(const Key('about-credits-link')));
    await tester.pumpAndSettle();
    expect(
      find.text('Third-party software licenses: NOTICES.txt'),
      findsOneWidget,
    );
    expect(find.textContaining('shared under'), findsWidgets);
  });
}
