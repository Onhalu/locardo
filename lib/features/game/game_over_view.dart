import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/locardo_button.dart';
import 'email_subscribe_card.dart';
import 'game_controller.dart';
import 'result_share.dart';
import 'result_share_card.dart';

class GameOverView extends ConsumerStatefulWidget {
  const GameOverView({super.key, required this.state});

  final GameState state;

  @override
  ConsumerState<GameOverView> createState() => _GameOverViewState();
}

class _GameOverViewState extends ConsumerState<GameOverView> {
  final GlobalKey _cardKey = GlobalKey();
  bool _busy = false;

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

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final text = _shareText(l10n);
    try {
      final png = await _pngBytes();
      final outcome = await shareResult(
        title: l10n.appTitle,
        text: text,
        url: '$gameUrl/',
        pngBytes: png,
      );
      if (!mounted) return;
      if (outcome.copied) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.shareCopied)));
      }
    } on Object {
      if (!mounted) return;
      await copyResultText(text);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.shareCopied)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download() async {
    final l10n = AppLocalizations.of(context);
    final png = await _pngBytes();
    if (png == null) return;
    await downloadResultPng(png);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.shareDownloaded)));
  }

  Future<void> _copy() async {
    final l10n = AppLocalizations.of(context);
    await copyResultText(_shareText(l10n));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.shareCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = widget.state;
    final best = ref.watch(bestStreakProvider);
    final scoreLabel = l10n.gameOverScore(state.score);
    final encodedText = Uri.encodeComponent(_shareText(l10n));
    final encodedUrl = Uri.encodeComponent('$gameUrl/');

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
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(l10n.gameOverTitle, style: theme.textTheme.headlineMedium),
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
                      onPressed: ref
                          .read(gameControllerProvider.notifier)
                          .newGame,
                    ),
                    LocardoButton(
                      key: const Key('share-result'),
                      variant: LocardoButtonVariant.secondary,
                      label: l10n.share,
                      icon: Icons.share,
                      lockAfterPress: false,
                      onPressed: _share,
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    LocardoButton(
                      key: const Key('share-download'),
                      variant: LocardoButtonVariant.secondary,
                      label: l10n.shareDownload,
                      icon: Icons.download,
                      lockAfterPress: false,
                      onPressed: _download,
                    ),
                    LocardoButton(
                      key: const Key('share-copy'),
                      variant: LocardoButtonVariant.secondary,
                      label: l10n.shareCopy,
                      icon: Icons.copy,
                      lockAfterPress: false,
                      onPressed: _copy,
                    ),
                    LocardoButton(
                      key: const Key('share-facebook'),
                      variant: LocardoButtonVariant.tertiary,
                      label: l10n.shareFacebook,
                      lockAfterPress: false,
                      onPressed: () => openShareUrl(
                        'https://www.facebook.com/sharer/sharer.php?u=$encodedUrl',
                      ),
                    ),
                    LocardoButton(
                      key: const Key('share-x'),
                      variant: LocardoButtonVariant.tertiary,
                      label: l10n.shareX,
                      lockAfterPress: false,
                      onPressed: () => openShareUrl(
                        'https://twitter.com/intent/tweet?text=$encodedText',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(l10n.leaderboardSoon, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const EmailSubscribeCard(),
      ],
    );
  }
}
