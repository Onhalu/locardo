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
import '../map/cz_map.dart';
import 'flip_card.dart';
import 'game_controller.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(gameControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                l10n.streakLabel(state.score),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: state.phase == GamePhase.over
                  ? _GameOverView(state: state)
                  : _RoundView(state: state),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundView extends ConsumerWidget {
  const _RoundView({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(gameControllerProvider.notifier);
    final revealed = state.phase == GamePhase.revealed;
    final challenge = state.challenge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 56,
          child: Center(
            child: revealed
                ? _ResultBanner(correct: state.answeredCorrectly)
                : Text(
                    l10n.questionPrompt,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
          ),
        ),
        const SizedBox(height: 8),
        _CardRow(challenge: challenge, revealed: revealed),
        const SizedBox(height: 20),
        SizedBox(
          height: 56,
          child: revealed
              ? Center(
                  child: FilledButton.icon(
                    autofocus: true,
                    onPressed: controller.next,
                    icon: Icon(
                      state.answeredCorrectly
                          ? Icons.arrow_forward
                          : Icons.flag,
                    ),
                    label: Text(
                      state.answeredCorrectly
                          ? l10n.nextChallenge
                          : l10n.showGameOver,
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: _AnswerButton(
                        label: l10n.answerCorrect,
                        icon: Icons.check,
                        color: validColor,
                        onPressed: () => controller.answer(true),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: _AnswerButton(
                        label: l10n.answerIncorrect,
                        icon: Icons.close,
                        color: invalidColor,
                        onPressed: () => controller.answer(false),
                      ),
                    ),
                  ],
                ),
        ),
        if (revealed) ...[
          const SizedBox(height: 24),
          _RevealDetails(challenge: challenge),
        ],
      ],
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: 140, minHeight: 52),
    child: FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    ),
  );
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.correct});

  final bool correct;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = correct ? validColor : invalidColor;
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            correct ? Icons.check_circle : Icons.cancel,
            color: color,
            size: 32,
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
    );
  }
}

class _CardRow extends ConsumerWidget {
  const _CardRow({required this.challenge, required this.revealed});

  final Challenge challenge;
  final bool revealed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(gameDataProvider);
    final duration = ref.watch(gameConfigProvider).flipDuration;
    final transitions = challenge.transitions;
    final children = <Widget>[];
    for (var i = 0; i < challenge.cards.length; i++) {
      final card = challenge.cards[i];
      if (i > 0) {
        children.add(
          _TransitionMarker(transition: transitions[i - 1], revealed: revealed),
        );
      }
      children.add(
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: FlipCard(
              key: ValueKey('${challenge.key}#$i'),
              card: card,
              position: i + 1,
              revealed: revealed,
              hasLocalImage: data.localImages.contains(card.assetPath),
              duration: duration,
            ),
          ),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: children,
    );
  }
}

class _TransitionMarker extends StatelessWidget {
  const _TransitionMarker({required this.transition, required this.revealed});

  final Transition<GameCard> transition;
  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Before the answer the marker is neutral and carries no information.
    final Widget icon = !revealed
        ? const Icon(Icons.arrow_forward, color: Colors.black38)
        : transition.isValid
        ? Icon(
            Icons.check_circle,
            color: validColor,
            semanticLabel: l10n.transitionOkShort,
          )
        : Icon(
            Icons.cancel,
            color: invalidColor,
            semanticLabel: l10n.transitionBadShort,
          );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: icon,
    );
  }
}

class _RevealDetails extends ConsumerWidget {
  const _RevealDetails({required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final data = ref.watch(gameDataProvider);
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
              _TransitionExplanation(index: i, transition: transitions[i]),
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
  const _TransitionExplanation({required this.index, required this.transition});

  final int index;
  final Transition<GameCard> transition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            transition.isValid ? Icons.check_circle : Icons.cancel,
            color: transition.isValid ? validColor : invalidColor,
            size: 20,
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
        // Clipboard access can be denied by the browser; let the player copy
        // the text manually instead.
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
              style: theme.textTheme.displaySmall,
            ),
            const SizedBox(height: 8),
            if (state.newRecord)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events, color: Color(0xFFE0A030)),
                  const SizedBox(width: 6),
                  Text(l10n.newRecord, style: theme.textTheme.titleMedium),
                ],
              )
            else
              Text(l10n.bestScore(best), style: theme.textTheme.titleMedium),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  autofocus: true,
                  onPressed: ref.read(gameControllerProvider.notifier).newGame,
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.playAgain),
                ),
                OutlinedButton.icon(
                  onPressed: share,
                  icon: const Icon(Icons.share),
                  label: Text(l10n.share),
                ),
                TextButton.icon(
                  onPressed: () => context.go('/'),
                  icon: const Icon(Icons.home),
                  label: Text(l10n.backToMenu),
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
