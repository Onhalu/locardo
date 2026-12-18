import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/game/flip_card.dart';
import 'package:locardo/features/map/cz_map.dart';

import '../support/pump_app.dart';

final _hiddenCode = RegExp(r'\b[ZV][1-4]\b');

void main() {
  testWidgets('card tap opens the front only and does not answer', (
    tester,
  ) async {
    await pumpLocardo(tester, size: const Size(390, 740), openGame: true);
    final card = tester.widget<FlipCard>(find.byType(FlipCard).first).card;

    await tester.tap(find.byType(FlipCard).first);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('card-detail-dialog')), findsOneWidget);
    expect(find.text(card.name), findsWidgets);
    expect(find.textContaining(_hiddenCode), findsNothing);
    expect(find.textContaining('m n. m.'), findsNothing);
    expect(find.textContaining('Kraj:'), findsNothing);
    if (card.fact != null) expect(find.text(card.fact!), findsNothing);
    expect(find.byType(CzMap), findsNothing);

    await tester.tap(find.byKey(const Key('card-detail-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('card-detail-dialog')), findsNothing);

    await tester.tap(find.byType(FlipCard).first);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('card-detail-dialog')), findsNothing);
  });

  testWidgets('after the answer the dialog shows the fact', (tester) async {
    await pumpLocardo(tester, size: const Size(1280, 800), openGame: true);
    final card = tester.widget<FlipCard>(find.byType(FlipCard).first).card;

    await tester.tap(find.byKey(const Key('answer-yes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('game-card-1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('card-detail-dialog')), findsOneWidget);
    expect(find.textContaining('Z${card.zone}'), findsWidgets);
    expect(find.textContaining('V${card.elevation}'), findsWidgets);
    expect(find.textContaining(card.region), findsWidgets);
    expect(find.text(card.fact!), findsOneWidget);

    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('card-detail-dialog')), findsNothing);
  });

  testWidgets('German detail marks the Czech fact', (tester) async {
    await pumpLocardo(tester, languageCode: 'de', openGame: true);
    await tester.tap(find.byKey(const Key('answer-yes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FlipCard).first);
    await tester.pumpAndSettle();
    expect(find.text('Tschechisch'), findsOneWidget);
    expect(find.text('Wissenswertes'), findsOneWidget);
  });
}
