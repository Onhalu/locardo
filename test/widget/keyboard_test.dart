import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/map/cz_map.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('1 and arrows answer once, Enter advances', (tester) async {
    await pumpLocardo(tester, openGame: true);

    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.pumpAndSettle();
    expect(find.byType(CzMap), findsOneWidget);
    final score = tester.widget<Text>(find.textContaining('Série:')).data;

    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(score!), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    final advanced =
        find.text('Konec hry').evaluate().isNotEmpty ||
        find.byType(CzMap).evaluate().isEmpty;
    expect(advanced, isTrue);
  });

  testWidgets('arrow right answers and space advances', (tester) async {
    await pumpLocardo(tester, openGame: true);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.byType(CzMap), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    final advanced =
        find.text('Konec hry').evaluate().isNotEmpty ||
        find.byType(CzMap).evaluate().isEmpty;
    expect(advanced, isTrue);
  });
}
