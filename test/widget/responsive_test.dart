import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:locardo/features/game/flip_card.dart';

import '../support/pump_app.dart';

void main() {
  const sizes = [Size(360, 740), Size(390, 740), Size(1280, 800)];
  const locales = ['cs', 'de', 'en'];
  const scales = [1.0, 1.3];

  for (final size in sizes) {
    for (final locale in locales) {
      for (final scale in scales) {
        testWidgets(
          'pyramid fits ${size.width.toInt()}x${size.height.toInt()} $locale x$scale',
          (tester) async {
            await pumpLocardo(
              tester,
              size: size,
              config: threeCardConfig,
              languageCode: locale,
              textScale: scale,
              openGame: true,
            );

            expect(tester.takeException(), isNull);
            expect(find.byType(FlipCard), findsNWidgets(3));
            final answers = tester.getRect(find.byKey(const Key('answer-yes')));
            expect(
              answers.bottom,
              lessThanOrEqualTo(size.height + 0.5),
              reason: 'answers must sit above the fold',
            );

            final texts = tester.widgetList<Text>(
              find.descendant(
                of: find.byType(FlipCard),
                matching: find.byType(Text),
              ),
            );
            for (final text in texts) {
              final fontSize = text.style?.fontSize;
              if (fontSize != null) {
                expect(fontSize, greaterThanOrEqualTo(12));
              }
            }

            await tester.tap(find.byKey(const Key('answer-yes')));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            final codes = tester.widgetList<Text>(
              find.descendant(
                of: find.byWidgetPredicate(
                  (widget) =>
                      widget.key is ValueKey<String> &&
                      (widget.key! as ValueKey<String>).value.startsWith(
                        'zone-badge-',
                      ),
                ),
                matching: find.byType(Text),
              ),
            );
            expect(codes, isNotEmpty);
            for (final code in codes) {
              expect(code.style?.fontSize, greaterThanOrEqualTo(20));
            }
          },
        );
      }
    }
  }
}
