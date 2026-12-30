import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/features/game/game_controller.dart';
import 'package:locardo/features/game/game_screen.dart';
import 'package:locardo/features/game/round_timer.dart';
import 'package:locardo/shared/widgets/streak_chip.dart';
import 'package:locardo/features/info/info_screens.dart';
import 'package:locardo/features/menu/menu_screen.dart';
import 'package:locardo/l10n/app_localizations.dart';
import 'package:locardo/shared/widgets/site_footer.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';

ProviderContainer _container(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(GameScreen, skipOffstage: false)),
);

GameController _game(WidgetTester tester) =>
    _container(tester).read(gameControllerProvider.notifier);

GameState _state(WidgetTester tester) =>
    _container(tester).read(gameControllerProvider);

int _remaining(WidgetTester tester) =>
    tester.widget<RoundTimerChip>(find.byType(RoundTimerChip)).remainingSeconds;

Future<void> _openHelp(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('game-how-to-play')));
  await tester.pumpAndSettle();
  expect(find.byType(HowToPlayScreen), findsOneWidget);
}

final _back = find.descendant(
  of: find.byType(HowToPlayScreen),
  matching: find.byType(BackButton),
);

Future<void> _closeHelp(WidgetTester tester) async {
  await tester.tap(_back);
  await tester.pumpAndSettle();
  expect(find.byType(HowToPlayScreen), findsNothing);
  expect(find.byType(GameScreen), findsOneWidget);
}

const _texts = {
  'cs': [
    'Vede trasa správně na východ?',
    'Je prostřední lokace správně?',
    'Od západu na východ, bez skoku mezi nížinou a horami.',
    'Otevřít Jak hrát',
  ],
  'en': [
    'Is the route heading east correctly?',
    'Is the middle location correct?',
    'From west to east, without jumping between lowlands and mountains.',
    'Open How to play',
  ],
  'de': [
    'Führt die Route richtig nach Osten?',
    'Ist der mittlere Ort richtig?',
    'Von Westen nach Osten, ohne Sprung zwischen Tiefland und Gebirge.',
    'Spielanleitung öffnen',
  ],
};

void main() {
  const sizes = [
    Size(320, 640),
    Size(360, 640),
    Size(390, 844),
    Size(1280, 800),
  ];

  for (final entry in _texts.entries) {
    for (final size in sizes) {
      for (final three in [false, true]) {
        testWidgets(
          'prompt and help fit ${size.width.toInt()}x${size.height.toInt()} '
          '${entry.key} ${three ? 'three' : 'two'} cards',
          (tester) async {
            final semantics = tester.ensureSemantics();
            try {
              await pumpLocardo(
                tester,
                size: size,
                languageCode: entry.key,
                config: three ? threeCardConfig : null,
                openGame: true,
              );
              expect(tester.takeException(), isNull);

              final question = find.text(entry.value[three ? 1 : 0]);
              final hint = find.byKey(const Key('question-hint'));
              expect(question, findsOneWidget);
              expect(hint, findsOneWidget);
              expect(
                tester.widget<Text>(hint).data,
                entry.value[2].replaceFirst(', ', ',\n'),
              );
              final qRect = tester.getRect(question);
              final hRect = tester.getRect(hint);
              expect(hRect.top, greaterThanOrEqualTo(qRect.bottom));
              expect(hRect.top - qRect.bottom, lessThanOrEqualTo(8));
              expect(
                tester.widget<Text>(hint).style!.fontSize!,
                lessThan(tester.widget<Text>(question).style!.fontSize!),
              );

              final l10n = AppLocalizations.of(
                tester.element(find.byType(GameScreen)),
              );
              expect(l10n.howToCard1Flow, contains(entry.value[0]));

              final help = find.byKey(const Key('game-how-to-play'));
              final helpRect = tester.getRect(help);
              final hearts = tester.getRect(
                find.byKey(const Key('lives-hearts')),
              );
              final footer = tester.getRect(find.byType(SiteFooter));
              expect(helpRect.width, greaterThanOrEqualTo(44));
              expect(helpRect.height, greaterThanOrEqualTo(44));
              expect(helpRect.left, greaterThanOrEqualTo(0));
              expect(hearts.left, greaterThanOrEqualTo(0));
              expect(hearts.right, lessThanOrEqualTo(size.width));
              expect(size.width - hearts.right, closeTo(12, 0.5));
              expect(hearts.bottom, lessThanOrEqualTo(footer.top));
              expect(helpRect.right, lessThanOrEqualTo(size.width));

              final appBar = tester.getRect(find.byType(AppBar));
              final streak = tester.getRect(find.byType(StreakChip));
              final icon = tester.getRect(
                find.byKey(const Key('game-how-to-play-icon')),
              );
              expect(helpRect.top, greaterThanOrEqualTo(appBar.top));
              expect(helpRect.bottom, lessThanOrEqualTo(appBar.bottom));
              expect(helpRect.left, greaterThanOrEqualTo(streak.right));
              expect(icon.left - streak.right, inInclusiveRange(0, 16));
              expect(icon.center.dy, closeTo(streak.center.dy, 2));
              expect(icon.width, lessThan(40));
              expect(icon.height, lessThan(40));
              expect(find.byTooltip(entry.value[3]), findsOneWidget);
              final node = tester.getSemantics(
                find.byWidgetPredicate(
                  (w) => w is IconButton && w.tooltip == entry.value[3],
                ),
              );
              expect('${node.label} ${node.tooltip}', contains(entry.value[3]));
              expect(node.flagsCollection.isButton, isTrue);

              final count = three ? 3 : 2;
              for (var i = 1; i <= count; i++) {
                final card = tester.getRect(find.byKey(Key('game-card-$i')));
                expect(find.byKey(Key('order-badge-$i')), findsOneWidget);
                expect(find.byKey(Key('transition-$i-${i + 1}')), findsNothing);
                expect(card.top, greaterThanOrEqualTo(hRect.bottom - 0.5));
                expect(card.overlaps(helpRect), isFalse);
              }

              for (final key in ['answer-yes', 'answer-no']) {
                final answer = tester.getRect(find.byKey(Key(key)));
                expect(helpRect.overlaps(answer), isFalse);
                // Before and after this change, the original centered layout
                // only has room beside the hearts from about 360 px upward.
                if (size.width >= 360) {
                  expect(hearts.overlaps(answer), isFalse);
                }
                expect(answer.bottom, lessThanOrEqualTo(footer.top));
              }
              final yes = tester.getRect(find.byKey(const Key('answer-yes')));
              final no = tester.getRect(find.byKey(const Key('answer-no')));
              expect((yes.left + no.right) / 2, closeTo(size.width / 2, 0.5));
              expect(hearts.center.dy, greaterThan(yes.top));
              expect(hearts.center.dy, lessThan(yes.bottom));
            } finally {
              semantics.dispose();
            }
          },
        );
      }
    }
  }

  testWidgets('help returns to the same round and blocks game shortcuts', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    var state = _state(tester);
    _game(tester).answer(state.challenge.isValid);
    await tester.pumpAndSettle();
    _game(tester).next();
    await tester.pumpAndSettle();
    state = _state(tester);
    _game(tester).answer(!state.challenge.isValid);
    await tester.pumpAndSettle();
    _game(tester).next();
    await tester.pumpAndSettle();

    final before = _state(tester);
    expect(before.score, 1);
    expect(before.lives, 1);

    await _openHelp(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_state(tester), same(before));

    await _closeHelp(tester);
    expect(_state(tester), same(before));
    expect(_state(tester).challenge, same(before.challenge));

    // Keyboard shortcuts work again after closing help.
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.pumpAndSettle();
    expect(_state(tester).phase, GamePhase.revealed);

    final revealed = _state(tester);
    await _openHelp(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(_state(tester), same(revealed));

    // System back also returns to the game.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HowToPlayScreen), findsNothing);
    expect(find.byType(GameScreen), findsOneWidget);
    expect(_state(tester), same(revealed));
  });

  testWidgets('timer pauses while help is open and resumes afterwards', (
    tester,
  ) async {
    await pumpLocardo(tester, openGame: true);
    for (var i = 0; i < 5; i++) {
      _game(tester).answer(_state(tester).challenge.isValid);
      await tester.pumpAndSettle();
      _game(tester).next();
      await tester.pumpAndSettle();
    }
    await tester.pump(const Duration(seconds: 3));
    final before = _state(tester);
    final remaining = _remaining(tester);
    expect(remaining, lessThan(15));

    await tester.tap(find.byKey(const Key('game-how-to-play')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(find.byType(HowToPlayScreen), findsOneWidget);
    expect(_state(tester), same(before));

    await tester.tap(_back);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HowToPlayScreen), findsNothing);
    expect(_remaining(tester), remaining);
    expect(
      tester.widget<RoundTimerChip>(find.byType(RoundTimerChip)).paused,
      isFalse,
    );

    await tester.pump(const Duration(seconds: 2));
    expect(_remaining(tester), remaining - 2);

    _game(tester).answer(_state(tester).challenge.isValid);
    await tester.pumpAndSettle();
    final pausedAt = _remaining(tester);
    await _openHelp(tester);
    await _closeHelp(tester);
    expect(_remaining(tester), pausedAt);
    expect(
      tester.widget<RoundTimerChip>(find.byType(RoundTimerChip)).paused,
      isTrue,
    );
  });

  testWidgets('menu still opens How to play and returns to the menu', (
    tester,
  ) async {
    await pumpLocardo(tester);
    await tester.tap(find.text('Jak hrát'));
    await tester.pumpAndSettle();
    expect(find.byType(HowToPlayScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MenuScreen), findsOneWidget);
    expect(find.byType(HowToPlayScreen), findsNothing);
  });
  testWidgets('German top bar fits a two-digit streak and timer at 360 px', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final bytes = File('assets/fonts/Onest[wght].ttf').readAsBytesSync();
      final loader = FontLoader('Onest')
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    });
    const size = Size(360, 640);
    await pumpLocardo(tester, size: size, languageCode: 'de', openGame: true);
    for (var i = 0; i < 10; i++) {
      _game(tester).answer(_state(tester).challenge.isValid);
      _game(tester).next();
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final appBar = find.byType(AppBar);
    final bar = tester.getRect(appBar);
    final home = tester.getRect(find.byKey(const Key('game-home')));
    final titleFinder = find.descendant(
      of: appBar,
      matching: find.text('Locardo'),
    );
    final title = tester.getRect(titleFinder);
    final titleParagraph = tester.renderObject<RenderParagraph>(titleFinder);
    expect(titleParagraph.didExceedMaxLines, isFalse);
    expect(
      title.width,
      greaterThanOrEqualTo(
        titleParagraph.getMaxIntrinsicWidth(double.infinity) - 0.5,
      ),
    );

    final timer = tester.getRect(find.byKey(const Key('round-timer')));
    final streakFinder = find.text('Serie: 10');
    expect(streakFinder, findsOneWidget);
    final streak = tester.getRect(streakFinder);
    final help = tester.getRect(find.byKey(const Key('game-how-to-play')));
    final rects = [home, title, timer, streak, help];
    for (var i = 0; i < rects.length; i++) {
      expect(rects[i].left, greaterThanOrEqualTo(bar.left));
      expect(rects[i].right, lessThanOrEqualTo(bar.right));
      expect(rects[i].top, greaterThanOrEqualTo(bar.top));
      expect(rects[i].bottom, lessThanOrEqualTo(bar.bottom));
      if (i > 0) {
        expect(
          rects[i].left,
          greaterThanOrEqualTo(rects[i - 1].right - 0.5),
          reason: 'top bar items must not overlap: $rects',
        );
      }
    }
  });
}
