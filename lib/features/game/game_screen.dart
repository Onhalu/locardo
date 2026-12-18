import 'package:flutter/services.dart';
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
import '../map/cz_map.dart';
import 'card_metrics.dart';
import 'card_row.dart';
import 'game_controller.dart';
import 'game_shortcuts.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    return GameShortcuts(
      phase: state.phase,
      onYes: () => controller.answer(true),
      onNo: () => controller.answer(false),
      onAdvance: controller.next,
      onReplay: controller.newGame,
      child: Scaffold(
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
                      child: _GameOverView(state: state),
                    ),
                  ),
                )
              : _RoundView(state: state),
        ),
        bottomNavigationBar: const SiteFooter(),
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = CardMetrics.paddingFor(viewport.width);
        final innerWidth = (constraints.maxWidth - pad * 2).clamp(
          80.0,
          double.infinity,
        );
        final questionHeight = measureQuestionHeight(
          question: prompt,
          maxWidth: innerWidth,
          textScaler: textScaler,
        );
        final metrics = CardMetrics.forBody(
          viewportWidth: viewport.width,
          bodyWidth: constraints.maxWidth,
          bodyHeight: constraints.maxHeight,
          questionHeight: questionHeight,
          cardCount: challenge.cards.length,
        );
        final cards = CardRow(
          key: _cardsKey,
          challenge: challenge,
          revealed: revealed,
          duration: duration,
          metrics: metrics,
        );
        final answers = revealed
            ? LocardoButton(
                label: state.answeredCorrectly
                    ? l10n.nextChallenge
                    : l10n.showGameOver,
                icon: state.answeredCorrectly
                    ? Icons.arrow_forward
                    : Icons.flag_outlined,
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
            ? _ResultBanner(correct: state.answeredCorrectly)
            : Text(
                prompt,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: questionTextStyle,
              );

        if (revealed) {
          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                pad,
                CardMetrics.topPadding,
                pad,
                CardMetrics.bottomPadding,
              ),
              child: Column(
                children: [
                  Align(alignment: Alignment.center, child: header),
                  const SizedBox(height: CardMetrics.questionGap),
                  cards,
                  const SizedBox(height: CardMetrics.answerGap),
                  Center(child: answers),
                  const SizedBox(height: 24),
                  _RevealDetails(challenge: challenge),
                ],
              ),
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.fromLTRB(
            pad,
            CardMetrics.topPadding,
            pad,
            CardMetrics.bottomPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(alignment: Alignment.topCenter, child: header),
              const SizedBox(height: CardMetrics.questionGap),
              Expanded(child: Center(child: cards)),
              const SizedBox(height: CardMetrics.answerGap),
              Center(child: answers),
            ],
          ),
        );
      },
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.correct});

  final bool correct;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final color = correct ? BrandColors.forest : BrandColors.error;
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
                  correct ? l10n.resultRight : l10n.resultWrong,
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
}

class _RevealDetails extends ConsumerStatefulWidget {
  const _RevealDetails({required this.challenge});

  final Challenge challenge;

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

    final explanation = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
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
        ),
      ),
    );

    final map = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.mapTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            CzMap(
              regions: data.regions,
              places: [
                for (var i = 0; i < challenge.cards.length; i++)
                  MapPlace(
                    number: i + 1,
                    location: data.coordinates[challenge.cards[i].id]!,
                    region: challenge.cards[i].region,
                  ),
              ],
              transitionsValid: [for (final t in transitions) t.isValid],
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < challenge.cards.length; i++)
              Text(
                '${i + 1}. ${challenge.cards[i].name} – ${l10n.cardRegion(challenge.cards[i].region)}',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );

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

class _GameOverView extends ConsumerWidget {
  const _GameOverView({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final best = ref.watch(bestStreakProvider);

    Future<void> share() async {
      final text = state.newRecord
          ? l10n.shareRecordText(state.score, gameUrl)
          : l10n.shareText(state.score, gameUrl);
      try {
        await Clipboard.setData(ClipboardData(text: text));
      } on Object {
        if (context.mounted) {
          await showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(l10n.share),
              content: SelectableText(text),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    MaterialLocalizations.of(context).closeButtonLabel,
                  ),
                ),
              ],
            ),
          );
        }
        return;
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.shareCopied)));
      }
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(l10n.gameOverTitle, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 16),
            Text(
              l10n.gameOverScore(state.score),
              style: theme.textTheme.displaySmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 8),
            if (state.newRecord)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events, color: BrandColors.forest),
                  const SizedBox(width: 6),
                  Text(l10n.newRecord, style: theme.textTheme.titleMedium),
                ],
              )
            else
              Text(
                l10n.bestScore(best),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                LocardoButton(
                  label: l10n.playAgain,
                  icon: Icons.replay,
                  onPressed: ref.read(gameControllerProvider.notifier).newGame,
                ),
                LocardoButton(
                  variant: LocardoButtonVariant.secondary,
                  label: l10n.share,
                  icon: Icons.share,
                  onPressed: share,
                ),
                LocardoButton(
                  variant: LocardoButtonVariant.tertiary,
                  label: l10n.backToMenu,
                  icon: Icons.home_outlined,
                  onPressed: () => context.go('/'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.leaderboardSoon, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
