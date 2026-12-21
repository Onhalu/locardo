import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/map/cz_map.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('desktop 1280x800 reveal shows summary, map and hearts', (
    tester,
  ) async {
    const size = Size(1280, 800);
    await pumpLocardo(tester, size: size, openGame: true);

    await tester.tap(find.byKey(const Key('answer-yes')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reveal-summary')), findsOneWidget);
    expect(find.byKey(const Key('reveal-map')), findsOneWidget);
    expect(find.byType(CzMap), findsOneWidget);
    expect(find.text('Mapa posuzovaných míst'), findsOneWidget);
    expect(find.textContaining('Řada byla seřazená'), findsOneWidget);
    expect(find.textContaining('karta'), findsWidgets);
    expect(find.byKey(const Key('lives-hearts')), findsOneWidget);

    final summary = tester.getRect(find.byKey(const Key('reveal-summary')));
    final mapCard = tester.getRect(find.byKey(const Key('reveal-map')));
    final map = tester.getRect(find.byType(CzMap));
    final hearts = tester.getRect(find.byKey(const Key('lives-hearts')));
    final next = tester.getRect(find.text('Další').first);

    expect(summary.top, greaterThanOrEqualTo(0));
    expect(summary.bottom, lessThanOrEqualTo(size.height + 0.5));
    expect(mapCard.bottom, lessThanOrEqualTo(size.height + 0.5));
    expect(map.bottom, lessThanOrEqualTo(size.height + 0.5));
    expect(map.height, greaterThan(80));
    expect(next.bottom, lessThanOrEqualTo(size.height + 0.5));
    expect(hearts.bottom, lessThanOrEqualTo(size.height + 0.5));
    expect(hearts.overlaps(next), isFalse);
    expect(tester.takeException(), isNull);
  });
}
