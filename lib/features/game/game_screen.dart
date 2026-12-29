import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../domain/challenge_generator.dart';
import '../../domain/game_card.dart';
import '../../domain/rules.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/answer_icon_button.dart';
import '../../shared/widgets/locardo_button.dart';
import '../../shared/widgets/mark_glyph.dart';
import '../../shared/widgets/site_footer.dart';
import '../../shared/widgets/streak_chip.dart';
import '../info/info_screens.dart';
import '../map/cz_map.dart';
import 'card_metrics.dart';
import 'card_row.dart';
import 'confetti_overlay.dart';
import 'game_controller.dart';
import 'game_help_button.dart';
import 'game_over_view.dart';
import 'game_shortcuts.dart';
import 'lives_hearts.dart';
import 'round_timer.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late final RoundTimerController _timer;
  final GlobalKey<GameOverViewState> _gameOverKey =
      GlobalKey<GameOverViewState>();
  int _confettiBurst = 0;
  int _seenScore = 0;
  GamePhase? _seenPhase;
  String? _seenRoundKey;
  bool _helpOpen = false;
  final FocusNode _gameFocus = FocusNode(debugLabel: 'game');

  @override
  void initState() {
    super.initState();
    final config = ref.read(gameConfigProvider);
    _timer = RoundTimerController(
      limit: config.roundTimeLimit,
      onTimeout: () {
        ref.read(gameControllerProvider.notifier).timeout();
      },
    );
  }

  @override
  void dispose() {
    _timer.dispose();
    _gameFocus.dispose();
    super.dispose();
  }

  void _syncTimer(GameState state) {
    final config = ref.read(gameConfigProvider);
    final timed = state.score >= config.timerFromStreak;
    final roundKey = state.challenge.key;
    final phaseChanged = _seenPhase != state.phase;
    final roundChanged = _seenRoundKey != roundKey;
    _seenPhase = state.phase;
    _seenRoundKey = roundKey;

    if (state.phase == GamePhase.deciding && timed) {
      if (!_timer.isActive || roundChanged || phaseChanged) {
        _timer.start();
      }
      if (_helpOpen) _timer.pause();
    } else if (state.phase == GamePhase.revealed && _timer.isRunning) {
      _timer.pause();
    } else if (state.phase != GamePhase.deciding &&
        state.phase != GamePhase.revealed) {
      _timer.stop();
    } else if (!timed && _timer.isActive) {
      _timer.stop();
    }
  }

  Future<void> _openHelp() async {
    if (_helpOpen) return;
    setState(() => _helpOpen = true);
    _timer.pause();
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => HowToPlayScreen(
          onBack: () {
            if (ModalRoute.of(routeContext)?.isCurrent ?? false) {
              Navigator.of(routeContext).pop();
            }
          },
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _helpOpen = false);
    final state = ref.read(gameControllerProvider);
    _syncTimer(state);
    if (state.phase == GamePhase.deciding && _timer.isPaused) {
      _timer.resume();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_helpOpen) _gameFocus.requestFocus();
    });
  }

  void _syncConfetti(GameState state) {
    if (state.score > _seenScore &&
        state.phase == GamePhase.revealed &&
        state.answeredCorrectly) {
      _confettiBurst += 1;
    }
    _seenScore = state.score;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final config = ref.watch(gameConfigProvider);
    _syncConfetti(state);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncTimer(ref.read(gameControllerProvider));
    });

    final footerReserve = 44.0 + MediaQuery.paddingOf(context).bottom;

    return GameShortcuts(
      phase: state.phase,
      enabled: !_helpOpen,
      focusNode: _gameFocus,
      onYes: () {
        if (!_helpOpen) controller.answer(true);
      },
      onNo: () {
        if (!_helpOpen) controller.answer(false);
      },
      onAdvance: () {
        if (!_helpOpen) controller.next();
      },
      onReplay: () {
        final gameOver = _gameOverKey.currentState;
        if (gameOver != null) {
          gameOver.requestPlayAgain();
        } else {
          controller.newGame();
        }
      },
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leading: IconButton(
                key: const Key('game-home'),
                tooltip: l10n.homeTooltip,
                onPressed: () => context.go('/'),
                icon: const Icon(Icons.home_outlined),
                iconSize: 26,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              ),
              titleSpacing: 0,
              title: Text(l10n.appTitle),
              actions: [
                ListenableBuilder(
                  listenable: _timer,
                  builder: (context, _) {
                    if (!_timer.isActive) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Center(
                        child: RoundTimerChip(
                          remainingSeconds: _timer.remainingSeconds,
                          paused: _timer.isPaused,
                          warningSeconds: config.timerWarningSeconds,
                        ),
                      ),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: StreakChip(
                      score: state.score,
                      label: l10n.streakLabel(state.score),
                    ),
                  ),
                ),
              ],
            ),
            body: SafeArea(
              top: false,
              bottom: false,
              child: state.phase == GamePhase.over
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: GameOverView(key: _gameOverKey, state: state),
                        ),
                      ),
                    )
                  : _RoundView(state: state),
            ),
            bottomNavigationBar: const SiteFooter(),
          ),
          if (state.phase != GamePhase.over)
            Positioned(
              right: 12,
              bottom: footerReserve,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GameHelpButton(
                    key: const Key('game-how-to-play'),
                    label: l10n.gameHowToPlayOpen,
                    onPressed: _openHelp,
                  ),
                  const SizedBox(width: 4),
                  LivesHearts(lives: state.lives, maxLives: config.maxLives),
                ],
              ),
            ),
          Positioned.fill(child: ConfettiOverlay(burstId: _confettiBurst)),
        ],
      ),
    );
  }
}

class _RoundView extends ConsumerStatefulWidget {
  const _RoundView({required this.state});

  final GameState state;

  @override
  ConsumerState<_RoundView> createState() => _RoundViewState();
}

class _RoundViewState extends ConsumerState<_RoundView> {
  /// Keeps the flip and the transition markers alive when the revealed
  /// layout reparents the card row into the scroll view.
  final GlobalKey _cardsKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(gameControllerProvider.notifier);
    final revealed = state.phase == GamePhase.revealed;
    final challenge = state.challenge;
    final duration = ref.watch(gameConfigProvider).flipDuration;
    final prompt = challenge.cards.length >= 3
        ? l10n.questionPromptThree
        : l10n.questionPromptTwo;
    final viewport = MediaQuery.sizeOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final wideReveal = viewport.width >= 1100;

    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = CardMetrics.paddingFor(viewport.width);
        final topPad = CardMetrics.topPaddingFor(viewport.width);
        final bottomPad = CardMetrics.bottomPaddingFor(viewport.width);
        final questionGap = CardMetrics.questionGapFor(viewport.width);
        final answerGap = CardMetrics.answerGapFor(viewport.width);
        final innerWidth = (constraints.maxWidth - pad * 2).clamp(
          80.0,
          double.infinity,
        );
        final questionHeight = measureQuestionHeight(
          question: prompt,
          hint: revealed ? null : l10n.questionHint,
          maxWidth: innerWidth,
          textScaler: textScaler,
        );
        final decidingMetrics = CardMetrics.forBody(
          viewportWidth: viewport.width,
          bodyWidth: constraints.maxWidth,
          bodyHeight: constraints.maxHeight,
          questionHeight: questionHeight,
          cardCount: challenge.cards.length,
        );
        CardRow cardsFor(CardMetrics metrics) => CardRow(
          key: _cardsKey,
          challenge: challenge,
          revealed: revealed,
          duration: duration,
          metrics: metrics,
        );
        final continueRun = state.canContinue;
        final answers = revealed
            ? LocardoButton(
                label: continueRun ? l10n.nextChallenge : l10n.showGameOver,
                icon: continueRun ? Icons.arrow_forward : Icons.flag_outlined,
                onPressed: controller.next,
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnswerIconButton(
                    key: const Key('answer-yes'),
                    kind: AnswerKind.yes,
                    semanticsLabel: l10n.answerCorrect,
                    onPressed: () => controller.answer(true),
                  ),
                  const SizedBox(width: 32),
                  AnswerIconButton(
                    key: const Key('answer-no'),
                    kind: AnswerKind.no,
                    semanticsLabel: l10n.answerIncorrect,
                    onPressed: () => controller.answer(false),
                  ),
                ],
              );
        final header = revealed
            ? _ResultBanner(state: state)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    prompt,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: questionTextStyle,
                  ),
                  const SizedBox(height: questionHintGap),
                  Text(
                    displayQuestionHint(
                      hint: l10n.questionHint,
                      maxWidth: innerWidth,
                      textScaler: textScaler,
                    ),
                    key: const Key('question-hint'),
                    textAlign: TextAlign.center,
                    style: questionHintStyle,
                  ),
                ],
              );

        if (revealed && wideReveal) {
          return Padding(
            padding: EdgeInsets.fromLTRB(pad, topPad, pad, bottomPad + 36),
            child: Column(
              children: [
                Align(alignment: Alignment.center, child: header),
                SizedBox(height: questionGap),
                Expanded(
                  flex: 4,
                  child: LayoutBuilder(
                    builder: (context, slot) {
                      final revealMetrics = CardMetrics.forReveal(
                        viewportWidth: viewport.width,
                        bodyWidth: constraints.maxWidth,
                        areaHeight: slot.maxHeight,
                        cardCount: challenge.cards.length,
                      );
                      return Center(child: cardsFor(revealMetrics));
                    },
                  ),
                ),
                SizedBox(height: answerGap),
                Center(child: answers),
                const SizedBox(height: 10),
                Expanded(
                  flex: 6,
                  child: _RevealDetails(challenge: challenge, fillHeight: true),
                ),
              ],
            ),
          );
        }

        final cards = cardsFor(decidingMetrics);

        if (revealed) {
          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.fromLTRB(pad, topPad, pad, bottomPad + 44),
              child: Column(
                children: [
                  Align(alignment: Alignment.center, child: header),
                  SizedBox(height: questionGap),
                  cards,
                  SizedBox(height: answerGap),
                  Center(child: answers),
                  const SizedBox(height: 24),
                  _RevealDetails(challenge: challenge),
                ],
              ),
            ),
          );
        }

        final lives = ref.watch(gameConfigProvider).maxLives;
        // Right margin + help button + gap + hearts, with a small allowance
        // for the hearts' border.
        final controlsWidth =
            12 +
            GameHelpButton.touchSize +
            4 +
            lives * LivesHearts.heartSize +
            (lives > 0 ? (lives - 1) * LivesHearts.gap : 0) +
            22;
        final shiftAnswers =
            CardMetrics.narrowBottomControls(viewport.width) &&
            !CardMetrics.stackedBottomControls(
              viewport.width,
              constraints.maxHeight,
            );

        return Padding(
          padding: EdgeInsets.fromLTRB(
            pad,
            topPad,
            pad,
            CardMetrics.decidingBottomPaddingFor(
              viewport.width,
              constraints.maxHeight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(alignment: Alignment.topCenter, child: header),
              SizedBox(height: questionGap),
              Expanded(child: Center(child: cards)),
              SizedBox(height: answerGap),
              shiftAnswers
                  ? Padding(
                      padding: EdgeInsets.only(
                        right: (controlsWidth - pad).clamp(0.0, double.infinity),
                      ),
                      child: Center(child: answers),
                    )
                  : Center(child: answers),
            ],
          ),
        );
      },
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final correct = state.answeredCorrectly;
    final color = correct ? BrandColors.forest : BrandColors.error;
    final label = _label(l10n);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: correct ? colors.successFill : colors.errorFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MarkGlyph(
                kind: correct ? MarkKind.check : MarkKind.cross,
                size: 26,
                color: color,
                strokeWidth: 3.2,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: color, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _label(AppLocalizations l10n) {
    if (state.answeredCorrectly) return l10n.resultRight;
    if (state.timedOut) {
      return state.lives > 0 ? l10n.resultTimeoutLifeLeft : l10n.timeExpired;
    }
    if (state.lives > 0) return l10n.resultWrongLifeLeft(state.lives);
    return l10n.resultWrong;
  }
}

class _RevealDetails extends ConsumerStatefulWidget {
  const _RevealDetails({required this.challenge, this.fillHeight = false});

  final Challenge challenge;
  final bool fillHeight;

  @override
  ConsumerState<_RevealDetails> createState() => _RevealDetailsState();
}

class _RevealDetailsState extends ConsumerState<_RevealDetails> {
  late final List<GlobalKey> _keys = [
    for (var i = 0; i < widget.challenge.transitions.length; i++) GlobalKey(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.sizeOf(context).width >= 600) return;
      final index = widget.challenge.transitions.indexWhere((t) => !t.isValid);
      if (index < 0) return;
      final target = _keys[index].currentContext;
      if (target == null) return;
      final reduce = MediaQuery.disableAnimationsOf(context);
      Scrollable.ensureVisible(
        target,
        alignment: 0.15,
        duration: reduce ? Duration.zero : const Duration(milliseconds: 280),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final data = ref.watch(gameDataProvider);
    final challenge = widget.challenge;
    final transitions = challenge.transitions;
    final fillHeight = widget.fillHeight;

    final explanationBody = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          challenge.isValid ? l10n.rowWasValid : l10n.rowWasInvalid,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < transitions.length; i++)
          _TransitionExplanation(
            key: _keys[i],
            index: i,
            transition: transitions[i],
          ),
      ],
    );

    final explanation = Card(
      key: const Key('reveal-summary'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: fillHeight
            ? SingleChildScrollView(child: explanationBody)
            : explanationBody,
      ),
    );

    final mapPlaces = [
      for (var i = 0; i < challenge.cards.length; i++)
        MapPlace(
          number: i + 1,
          location: data.coordinates[challenge.cards[i].id]!,
          region: challenge.cards[i].region,
        ),
    ];
    final placeLines = [
      for (var i = 0; i < challenge.cards.length; i++)
        Text(
          '${i + 1}. ${challenge.cards[i].localizedName(Localizations.localeOf(context).languageCode)} – '
          '${l10n.cardRegion(challenge.cards[i].localizedRegion(Localizations.localeOf(context).languageCode))}',
          style: theme.textTheme.bodySmall,
        ),
    ];

    final mapContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.mapTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        if (fillHeight)
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return FittedBox(
                  fit: BoxFit.contain,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: CzMap(
                      regions: data.regions,
                      places: mapPlaces,
                      transitionsValid: [
                        for (final t in transitions) t.isValid,
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        else
          CzMap(
            regions: data.regions,
            places: mapPlaces,
            transitionsValid: [for (final t in transitions) t.isValid],
          ),
        const SizedBox(height: 8),
        ...placeLines,
      ],
    );

    final map = Card(
      key: const Key('reveal-map'),
      child: Padding(padding: const EdgeInsets.all(16), child: mapContent),
    );

    if (fillHeight) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 2, child: SizedBox.expand(child: explanation)),
          const SizedBox(width: 12),
          Expanded(flex: 3, child: SizedBox.expand(child: map)),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 760) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: explanation),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: map),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [explanation, const SizedBox(height: 12), map],
        );
      },
    );
  }
}

class _TransitionExplanation extends StatelessWidget {
  const _TransitionExplanation({
    super.key,
    required this.index,
    required this.transition,
  });

  final int index;
  final Transition<GameCard> transition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.colors;
    final from = transition.from;
    final to = transition.to;
    final lines = transition.isValid
        ? [
            l10n.transitionValid(
              from.zone,
              to.zone,
              from.elevation,
              to.elevation,
            ),
          ]
        : [
            if (!transition.zoneOk) l10n.zoneBackwards(from.zone, to.zone),
            if (!transition.elevationOk)
              l10n.elevationJump(from.elevation, to.elevation),
          ];
    final color = transition.isValid ? BrandColors.forest : BrandColors.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DecoratedBox(
        decoration: transition.isValid
            ? const BoxDecoration()
            : BoxDecoration(
                color: colors.errorFill,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: BrandColors.error),
              ),
        child: Padding(
          padding: EdgeInsets.all(transition.isValid ? 0 : 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MarkGlyph(
                kind: transition.isValid ? MarkKind.check : MarkKind.cross,
                size: 20,
                color: color,
                strokeWidth: 2.6,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.transitionCards(index + 1, index + 2),
                      style: theme.textTheme.labelLarge,
                    ),
                    for (final line in lines)
                      Text(line, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
