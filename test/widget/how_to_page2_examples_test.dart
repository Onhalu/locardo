import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:locardo/core/theme/brand_colors.dart';
import 'package:locardo/domain/game_card.dart';
import 'package:locardo/domain/rules.dart';
import 'package:locardo/features/info/how_to_link_examples.dart';
import 'package:locardo/shared/widgets/mark_glyph.dart';

import '../support/pump_app.dart';

void main() {
  test('page 2 examples use real catalog places and the live link rules', () {
    final cards = {
      for (final raw
          in (jsonDecode(File('karetni_vyslap_karty.json').readAsStringSync())
                  as Map<String, dynamic>)['karty']
              as List<dynamic>)
        (raw as Map<String, dynamic>)['id'] as int: raw,
    };

    void expectPlace(HowToExamplePlace place) {
      final raw = cards[place.id]!;
      expect(raw['nazev'], place.name);
      expect(raw['zona'], place.zone);
      expect(raw['vyska'], place.elevation);
    }

    expectPlace(howToCorrectFrom);
    expectPlace(howToCorrectTo);
    expectPlace(howToIncorrectFrom);
    expectPlace(howToIncorrectTo);

    final correct = Transition(
      Profile(howToCorrectFrom.zone, howToCorrectFrom.elevation),
      Profile(howToCorrectTo.zone, howToCorrectTo.elevation),
    );
    final incorrect = Transition(
      Profile(howToIncorrectFrom.zone, howToIncorrectFrom.elevation),
      Profile(howToIncorrectTo.zone, howToIncorrectTo.elevation),
    );
    expect(correct.isValid, isTrue);
    expect(correct.zoneOk, isTrue);
    expect(correct.elevationOk, isTrue);
    expect(incorrect.isValid, isFalse);
    expect(incorrect.zoneOk, isFalse);
    expect(incorrect.elevationOk, isTrue);
  });

  const sizes = [Size(390, 844), Size(1280, 800)];
  const locales = [
    (
      code: 'cs',
      menu: 'Jak hrát',
      heading: 'Příklady spojení',
      correctReason: 'Z1 → Z3: postup na východ, výška o 1 pásmo',
      incorrectReason: 'Z4 → Z2: vracíš se na západ',
    ),
    (
      code: 'en',
      menu: 'How to play',
      heading: 'Link examples',
      correctReason: 'Z1 → Z3: moving east, elevation changes by 1',
      incorrectReason: 'Z4 → Z2: turning back west',
    ),
    (
      code: 'de',
      menu: 'Spielanleitung',
      heading: 'Verbindungsbeispiele',
      correctReason: 'Z1 → Z3: nach Osten, Höhe +1',
      incorrectReason: 'Z4 → Z2: Rückkehr nach Westen',
    ),
  ];

  for (final size in sizes) {
    for (final locale in locales) {
      testWidgets(
        'how-to page 2 shows real-place examples at ${size.width.toInt()}x${size.height.toInt()} ${locale.code}',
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
          expect(correct.left, greaterThanOrEqualTo(card.left - 0.5));
          expect(correct.right, lessThanOrEqualTo(card.right + 0.5));
          expect(incorrect.top, greaterThanOrEqualTo(correct.bottom - 0.5));
          if (size.width >= 1280) {
            expect(correct.top, greaterThanOrEqualTo(card.top - 0.5));
            expect(incorrect.bottom, lessThanOrEqualTo(card.bottom + 0.5));
          }

          for (final code in ['V3', 'V2', 'V1']) {
            final band = tester.getSize(find.byKey(Key('how-to-elev-$code')));
            expect(
              band.height,
              greaterThanOrEqualTo(36),
              reason: '$code band must keep its natural height',
            );
          }
          final v3Text = tester.widget<Text>(
            find.text(
              locale.code == 'en'
                  ? 'mountains and ridge routes, above ~1,000 m'
                  : locale.code == 'de'
                  ? 'Gebirge und Kammwege, über ~1.000 m'
                  : 'hornatiny a hřebenové trasy, nad ~1 000 m',
            ),
          );
          expect(v3Text.maxLines, 2);
          expect(v3Text.overflow, isNot(TextOverflow.ellipsis));

          final pageScroll = tester.state<ScrollableState>(
            find.descendant(
              of: find.byKey(const Key('how-to-card-2')),
              matching: find.byType(Scrollable),
            ),
          );
          if (size.width >= 1280) {
            expect(
              pageScroll.position.maxScrollExtent,
              0,
              reason: 'desktop page 2 should fit without scrolling',
            );
          } else {
            await tester.ensureVisible(
              find.byKey(const Key('how-to-link-incorrect')),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }

          // Example places show the card name in the UI language.
          final names = {
            for (final place in [
              howToCorrectFrom,
              howToCorrectTo,
              howToIncorrectFrom,
              howToIncorrectTo,
            ])
              place.id: place.name,
          };
          final translations = jsonDecode(
            File('assets/data/card_translations.json').readAsStringSync(),
          ) as Map<String, dynamic>;
          for (final entry in names.entries) {
            final expected = locale.code == 'cs'
                ? entry.value
                : ((translations['${entry.key}']
                              as Map<String, dynamic>)[locale.code]
                          as Map<String, dynamic>)['nazev']
                      as String;
            expect(
              find.text(expected),
              findsOneWidget,
              reason: 'card ${entry.key} in ${locale.code}',
            );
          }
          expect(find.text('Z1 · V2'), findsOneWidget);
          expect(find.text('Z3 · V3'), findsOneWidget);
          expect(find.text('Z4 · V3'), findsOneWidget);
          expect(find.text('Z2 · V2'), findsOneWidget);
          expect(find.textContaining(locale.correctReason), findsOneWidget);
          expect(find.textContaining(locale.incorrectReason), findsOneWidget);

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
