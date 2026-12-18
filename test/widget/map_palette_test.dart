import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/core/theme/brand_colors.dart';
import 'package:locardo/core/theme/map_zone_colors.dart';
import 'package:locardo/features/map/cz_map.dart';

import '../support/pump_app.dart';

void main() {
  test('leg styles keep a solid and a dashed route', () {
    expect(MapLegStyle.forTransition(true).dashed, isFalse);
    expect(MapLegStyle.forTransition(true).color, BrandColors.forest);
    expect(MapLegStyle.forTransition(false).dashed, isTrue);
    expect(MapLegStyle.forTransition(false).color, BrandColors.error);
  });

  testWidgets('legend names every zone and a drag scrolls without selecting', (
    tester,
  ) async {
    await pumpLocardo(tester, size: const Size(800, 700), openGame: true);
    await tester.tap(find.byKey(const Key('answer-yes')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Z1 Západní brána'), findsOneWidget);
    expect(find.textContaining('Z2 Srdce Čech'), findsOneWidget);
    expect(find.textContaining('Z3 Českomoravská osa'), findsOneWidget);
    expect(find.textContaining('Z4 Moravská brána'), findsOneWidget);
    expect(find.textContaining('Rozvodí'), findsNothing);

    final before = tester.getTopLeft(find.byType(CzMap)).dy;
    await tester.drag(find.byType(CzMap), const Offset(0, -180));
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(find.byType(CzMap)).dy;
    expect(after, lessThan(before - 20));
    expect(
      find.text('Klepnutím na kraj zobrazíš jeho název a zónu.'),
      findsOneWidget,
    );
  });
}
