import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:locardo/core/theme/brand_colors.dart';
import 'package:locardo/shared/widgets/mark_glyph.dart';

import '../support/pump_app.dart';

void main() {
  const sizes = [Size(390, 844), Size(1280, 800)];
  const locales = [
    (code: 'cs', menu: 'Jak hrát', heading: 'Příklady spojení'),
    (code: 'en', menu: 'How to play', heading: 'Link examples'),
    (code: 'de', menu: 'Spielanleitung', heading: 'Verbindungsbeispiele'),
  ];

  for (final size in sizes) {
    for (final locale in locales) {
      testWidgets(
        'how-to page 2 shows link examples at ${size.width.toInt()}x${size.height.toInt()} ${locale.code}',
        (tester) async {
          await pumpLocardo(tester, size: size, languageCode: locale.code);
          await tester.tap(find.text(locale.menu));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('how-to-next')));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.byKey(const Key('how-to-card-2')), findsOneWidget);
          expect(find.text(locale.heading), findsOneWidget);
          expect(find.byKey(const Key('how-to-link-correct')), findsOneWidget);
          expect(
            find.byKey(const Key('how-to-link-incorrect')),
            findsOneWidget,
          );

          final card = tester.getRect(find.byKey(const Key('how-to-card-2')));
          final correct = tester.getRect(
            find.byKey(const Key('how-to-link-correct')),
          );
          final incorrect = tester.getRect(
            find.byKey(const Key('how-to-link-incorrect')),
          );
          expect(correct.top, greaterThanOrEqualTo(card.top - 0.5));
          expect(incorrect.top, greaterThanOrEqualTo(card.top - 0.5));
          expect(correct.bottom, lessThanOrEqualTo(card.bottom + 0.5));
          expect(incorrect.bottom, lessThanOrEqualTo(card.bottom + 0.5));
          expect(correct.left, greaterThanOrEqualTo(card.left - 0.5));
          expect(incorrect.right, lessThanOrEqualTo(card.right + 0.5));
          expect(correct.right, lessThanOrEqualTo(incorrect.left + 0.5));

          expect(
            find.descendant(
              of: find.byKey(const Key('how-to-card-2')),
              matching: find.byType(Scrollable),
            ),
            findsNothing,
          );

          final check = tester.widget<MarkGlyph>(
            find.descendant(
              of: find.byKey(const Key('how-to-link-correct')),
              matching: find.byType(MarkGlyph),
            ),
          );
          final cross = tester.widget<MarkGlyph>(
            find.descendant(
              of: find.byKey(const Key('how-to-link-incorrect')),
              matching: find.byType(MarkGlyph),
            ),
          );
          expect(check.kind, MarkKind.check);
          expect(cross.kind, MarkKind.cross);
          expect(find.byIcon(Icons.check), findsNothing);
          expect(find.byIcon(Icons.close), findsNothing);
          expect(find.byIcon(Icons.check_rounded), findsNothing);
          expect(find.byIcon(Icons.close_rounded), findsNothing);

          expect(
            find.descendant(
              of: find.byKey(const Key('how-to-link-correct')),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Container &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration! as BoxDecoration).color ==
                        BrandColors.answerYes,
              ),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: find.byKey(const Key('how-to-link-incorrect')),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Container &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration! as BoxDecoration).color ==
                        BrandColors.terracotta,
              ),
            ),
            findsOneWidget,
          );

          expect(find.text('Z1'), findsWidgets);
          expect(find.text('Z3'), findsWidgets);
          expect(find.text('Z2'), findsWidgets);
          expect(find.text('V2'), findsWidgets);
          expect(find.text('V3'), findsWidgets);
          expect(find.text('V1'), findsWidgets);

          final v3Label = tester.widget<Text>(
            find.text(
              locale.code == 'en'
                  ? 'mountains and ridge routes, above ~1,000 m'
                  : locale.code == 'de'
                  ? 'Gebirge und Kammwege, über ~1.000 m'
                  : 'hornatiny a hřebenové trasy, nad ~1 000 m',
            ),
          );
          expect(v3Label.style?.color, BrandColors.cream);
        },
      );
    }
  }
}
