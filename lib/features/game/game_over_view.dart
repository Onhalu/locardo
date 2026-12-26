import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/analytics_service.dart';
import '../../services/result_share_service.dart';
import '../../shared/widgets/locardo_button.dart';
import 'email_subscribe_card.dart';
import 'game_controller.dart';
import 'result_share.dart';
import 'result_share_card.dart';

/// Compact width shared by the Game Over card and the email-capture step.
const gameOverCardMaxWidth = 560.0;

class GameOverView extends ConsumerStatefulWidget {
  const GameOverView({super.key, required this.state});

  final GameState state;

  @override
  ConsumerState<GameOverView> createState() => GameOverViewState();
}

class GameOverViewState extends ConsumerState<GameOverView> {
  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;
  bool _shareOpen = false;
  EmailLeaveTarget? _pendingLeave;

  String _shareText(AppLocalizations l10n) {
    final state = widget.state;
    return state.newRecord
        ? l10n.shareRecordText(state.score, gameUrl)
        : l10n.shareText(state.score, gameUrl);
  }

  Future<Uint8List?> _pngBytes() async {
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _download() async {
    final l10n = AppLocalizations.of(context);
    final png = await _pngBytes();
    if (png == null) return;
    await downloadResultPng(png);
    ref.read(analyticsProvider.notifier).trackShare(
      method: 'download',
      score: widget.state.score,
      language: ref.read(localeProvider).languageCode,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.shareDownloaded)));
  }

  Future<void> _copy() async {
    final l10n = AppLocalizations.of(context);
    await copyResultText(_shareText(l10n));
    ref.read(analyticsProvider.notifier).trackShare(
      method: 'copy',
      score: widget.state.score,
      language: ref.read(localeProvider).languageCode,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.shareCopied)));
  }

  void requestPlayAgain() => _requestLeave(EmailLeaveTarget.playAgain);

  void _requestLeave(EmailLeaveTarget target) {
    if (_pendingLeave != null) return;
    setState(() => _pendingLeave = target);
  }

  void _completeLeave() {
    final target = _pendingLeave;
    if (target == null) return;
    if (target == EmailLeaveTarget.playAgain) {
      ref.read(gameControllerProvider.notifier).newGame();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = widget.state;
    final best = ref.watch(bestStreakProvider);
    final scoreLabel = l10n.gameOverScore(state.score);
    final lang = ref.watch(localeProvider).languageCode;
    final showingEmail = _pendingLeave != null;

    return Column(
      children: [
        IgnorePointer(
          child: SizedBox(
            width: 0,
            height: 0,
            child: OverflowBox(
              maxWidth: ResultShareCard.size,
              maxHeight: ResultShareCard.size,
              alignment: Alignment.topLeft,
              child: Transform.translate(
                offset: const Offset(-4000, 0),
                child: RepaintBoundary(
                  key: _cardKey,
                  child: ResultShareCard(
                    headline: l10n.shareCardHeadline,
                    scoreLabel: scoreLabel,
                    recordLabel: state.newRecord ? l10n.newRecord : null,
                    footer: 'locardo.limitlessdreams.cz',
                  ),
                ),
              ),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = math.min(gameOverCardMaxWidth, constraints.maxWidth);
            return SizedBox(
              width: width,
              child: Card(
                key: const Key('game-over-card'),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: showingEmail
                      ? EmailSubscribeCard(
                          leaveTarget: _pendingLeave!,
                          onContinue: _completeLeave,
                        )
                      : Column(
                          children: [
                            Text(
                              l10n.gameOverTitle,
                              style: theme.textTheme.headlineMedium,
                            ),
                            if (state.timedOut) ...[
                              const SizedBox(height: 8),
                              Text(
                                l10n.timeExpired,
                                key: const Key('time-expired'),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: BrandColors.terracotta,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Text(
                              scoreLabel,
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (state.newRecord)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.emoji_events,
                                    color: BrandColors.forest,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.newRecord,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ],
                              )
                            else
                              Text(
                                l10n.bestScore(best),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 24),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              alignment: WrapAlignment.center,
                              children: [
                                LocardoButton(
                                  key: const Key('game-over-play-again'),
                                  label: l10n.playAgain,
                                  icon: Icons.replay,
                                  lockAfterPress: false,
                                  onPressed: requestPlayAgain,
                                ),
                                LocardoButton(
                                  key: const Key('share-result'),
                                  variant: LocardoButtonVariant.secondary,
                                  label: l10n.share,
                                  icon: Icons.share,
                                  lockAfterPress: false,
                                  onPressed: () =>
                                      setState(() => _shareOpen = !_shareOpen),
                                ),
                                LocardoButton(
                                  key: const Key('game-over-menu'),
                                  variant: LocardoButtonVariant.tertiary,
                                  label: l10n.backToMenu,
                                  icon: Icons.home_outlined,
                                  lockAfterPress: false,
                                  onPressed: () =>
                                      _requestLeave(EmailLeaveTarget.menu),
                                ),
                              ],
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.topCenter,
                              child: _shareOpen
                                  ? Padding(
                                      key: const Key('share-options'),
                                      padding: const EdgeInsets.only(top: 16),
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        alignment: WrapAlignment.center,
                                        children: [
                                          LocardoButton(
                                            key: const Key('share-facebook'),
                                            variant:
                                                LocardoButtonVariant.secondary,
                                            label: l10n.shareFacebook,
                                            lockAfterPress: false,
                                            onPressed: () {
                                              ref
                                                  .read(
                                                    analyticsProvider.notifier,
                                                  )
                                                  .trackShare(
                                                    method: 'facebook',
                                                    score: state.score,
                                                    language: lang,
                                                  );
                                              openShareUrl(
                                                const ResultShareService()
                                                    .facebookSharerUrl(
                                                  score: state.score,
                                                  best: best,
                                                  lang: lang,
                                                ),
                                              );
                                            },
                                          ),
                                          LocardoButton(
                                            key: const Key('share-download'),
                                            variant:
                                                LocardoButtonVariant.secondary,
                                            label: l10n.shareDownload,
                                            icon: Icons.download,
                                            lockAfterPress: false,
                                            onPressed: _busy
                                                ? null
                                                : () async {
                                                    setState(
                                                      () => _busy = true,
                                                    );
                                                    try {
                                                      await _download();
                                                    } finally {
                                                      if (mounted) {
                                                        setState(
                                                          () => _busy = false,
                                                        );
                                                      }
                                                    }
                                                  },
                                          ),
                                          LocardoButton(
                                            key: const Key('share-copy'),
                                            variant:
                                                LocardoButtonVariant.secondary,
                                            label: l10n.shareCopy,
                                            icon: Icons.copy,
                                            lockAfterPress: false,
                                            onPressed: _copy,
                                          ),
                                        ],
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.leaderboardSoon,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
