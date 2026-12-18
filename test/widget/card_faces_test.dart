import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:locardo/core/theme/brand_colors.dart';
import 'package:locardo/features/game/card_type_icon.dart';
import 'package:locardo/features/game/flip_card.dart';

import '../support/pump_app.dart';

final _hiddenCode = RegExp(r'\b[ZV][1-4]\b');

void main() {
  testWidgets('front hides the answer and the back shows sage and beige', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    final card = tester.widget<FlipCard>(find.byType(FlipCard).first).card;

    expect(find.textContaining(_hiddenCode), findsNothing);
    expect(find.text('#${card.id}'), findsWidgets);
    expect(find.text(card.name), findsWidgets);
    expect(find.byType(CardTypeIcon), findsWidgets);
    expect(find.byIcon(Icons.forest), findsNothing);
    expect(find.byIcon(Icons.castle), findsNothing);
    if (card.fact != null) {
      expect(find.text(card.fact!), findsNothing);
    }
    expect(
      find.descendant(
        of: find.byType(FlipCard),
        matching: find.byWidgetPredicate((widget) {
          if (widget is! DecoratedBox) return false;
          final decoration = widget.decoration;
          return decoration is BoxDecoration &&
              decoration.boxShadow != null &&
              decoration.boxShadow!.isNotEmpty;
        }),
      ),
      findsNothing,
    );

    final ratio = tester.widget<AspectRatio>(
      find
          .descendant(
            of: find.byType(FlipCard).first,
            matching: find.byType(AspectRatio),
          )
          .first,
    );
    expect(ratio.aspectRatio, closeTo(2 / 3, 0.001));

    await tester.tap(find.byKey(const Key('answer-yes')));
    await tester.pumpAndSettle();

    final zone = tester.widget<Container>(
      find.descendant(
        of: find.byKey(ValueKey('zone-badge-${card.id}')),
        matching: find.byType(Container),
      ),
    );
    final elevation = tester.widget<Container>(
      find.descendant(
        of: find.byKey(ValueKey('elevation-badge-${card.id}')),
        matching: find.byType(Container),
      ),
    );
    expect((zone.decoration! as BoxDecoration).color, BrandColors.sage);
    expect((elevation.decoration! as BoxDecoration).color, BrandColors.beige);
    final code = tester.widget<Text>(
      find.descendant(
        of: find.byKey(ValueKey('zone-badge-${card.id}')),
        matching: find.byType(Text),
      ),
    );
    expect(code.style?.fontSize, greaterThanOrEqualTo(20));
    expect(code.style?.fontWeight, FontWeight.w800);
    expect(find.text(card.region), findsWidgets);
    if (card.elevationMeters != null) {
      expect(find.textContaining('m n. m.'), findsWidgets);
    }
  });
}
