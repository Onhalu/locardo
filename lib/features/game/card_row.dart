import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../domain/challenge_generator.dart';
import '../../domain/game_card.dart';
import '../../domain/rules.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/mark_glyph.dart';
import 'card_metrics.dart';
import 'flip_card.dart';

/// Two cards in a row, or three cards in a pyramid (1 and 3 on top, 2 centered
/// underneath). Reading and tab order is always 1, 2, 3.
class CardRow extends StatelessWidget {
  const CardRow({
    super.key,
    required this.challenge,
    required this.revealed,
    required this.duration,
    required this.metrics,
  });

  final Challenge challenge;
  final bool revealed;
  final Duration duration;
  final CardMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final cards = challenge.cards;
    if (cards.length >= 3) {
      return _Pyramid(
        challenge: challenge,
        revealed: revealed,
        duration: duration,
        metrics: metrics,
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _CardSlot(
          challenge: challenge,
          index: 0,
          revealed: revealed,
          duration: duration,
          width: metrics.cardWidth,
        ),
        SizedBox(
          width: metrics.pairGap,
          child: Padding(
            padding: EdgeInsets.only(top: metrics.cardHeight / 2 - 14),
            child: TransitionMarker(
              from: 1,
              to: 2,
              transition: challenge.transitions.first,
              revealed: revealed,
              delay: duration + const Duration(milliseconds: 80),
              compact: false,
            ),
          ),
        ),
        _CardSlot(
          challenge: challenge,
          index: 1,
          revealed: revealed,
          duration: duration,
          width: metrics.cardWidth,
        ),
      ],
    );
  }
}

class _Pyramid extends StatelessWidget {
  const _Pyramid({
    required this.challenge,
    required this.revealed,
    required this.duration,
    required this.metrics,
  });

  final Challenge challenge;
  final bool revealed;
  final Duration duration;
  final CardMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final cardWidth = metrics.cardWidth;
    final slotHeight = metrics.cardHeight + CardMetrics.badgeBlock;
    final rowWidth = cardWidth * 2 + metrics.pairGap;
    const band = CardMetrics.markerBand;
    final transitions = challenge.transitions;

    return Center(
      child: SizedBox(
        width: rowWidth,
        height: slotHeight + band + slotHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: 0,
              width: cardWidth,
              child: _CardSlot(
                challenge: challenge,
                index: 0,
                revealed: revealed,
                duration: duration,
                width: cardWidth,
              ),
            ),
            Positioned(
              left: (rowWidth - cardWidth) / 2,
              top: slotHeight + band,
              width: cardWidth,
              child: _CardSlot(
                challenge: challenge,
                index: 1,
                revealed: revealed,
                duration: duration,
                width: cardWidth,
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              width: cardWidth,
              child: _CardSlot(
                challenge: challenge,
                index: 2,
                revealed: revealed,
                duration: duration,
                width: cardWidth,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: slotHeight - 4,
              height: band + 8,
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: const Alignment(-0.2, 0.4),
                      child: TransitionMarker(
                        from: 1,
                        to: 2,
                        transition: transitions[0],
                        revealed: revealed,
                        delay: duration + const Duration(milliseconds: 80),
                        compact: false,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: const Alignment(0.2, -0.2),
                      child: TransitionMarker(
                        from: 2,
                        to: 3,
                        transition: transitions[1],
                        revealed: revealed,
                        delay: duration + const Duration(milliseconds: 160),
                        compact: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardSlot extends StatelessWidget {
  const _CardSlot({
    required this.challenge,
    required this.index,
    required this.revealed,
    required this.duration,
    required this.width,
  });

  final Challenge challenge;
  final int index;
  final bool revealed;
  final Duration duration;
  final double width;

  @override
  Widget build(BuildContext context) {
    final position = index + 1;
    return SizedBox(
      key: Key('game-card-$position'),
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FlipCard(
            key: ValueKey('flip-${challenge.key}-$position'),
            card: challenge.cards[index],
            position: position,
            index: index,
            revealed: revealed,
            duration: duration,
            roundKey: challenge.key,
          ),
          const SizedBox(height: 2),
          _OrderBadge(position: position),
        ],
      ),
    );
  }
}

class _OrderBadge extends StatelessWidget {
  const _OrderBadge({required this.position});

  final int position;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('order-badge-$position'),
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: BrandColors.neutral,
        border: Border.all(color: BrandColors.forest),
      ),
      child: Text(
        '$position',
        style: onest(fontSize: 12, weight: FontWeight.w700, height: 1.2),
      ),
    );
  }
}

/// Neutral arrow before the answer. The tick or cross appears only once the
/// second card of the pair has finished turning.
class TransitionMarker extends StatefulWidget {
  const TransitionMarker({
    super.key,
    required this.from,
    required this.to,
    required this.transition,
    required this.revealed,
    required this.delay,
    required this.compact,
  });

  final int from;
  final int to;
  final Transition<GameCard> transition;
  final bool revealed;
  final Duration delay;
  final bool compact;

  @override
  State<TransitionMarker> createState() => _TransitionMarkerState();
}

class _TransitionMarkerState extends State<TransitionMarker>
    with TickerProviderStateMixin {
  late final AnimationController _wait = AnimationController(
    vsync: this,
    duration: widget.delay,
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  bool _reduce = false;

  @override
  void initState() {
    super.initState();
    _wait.addStatusListener((status) {
      if (status == AnimationStatus.completed &&
          widget.revealed &&
          !widget.transition.isValid &&
          !_reduce) {
        _shake.forward(from: 0);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduce = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(TransitionMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.revealed && !oldWidget.revealed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.revealed) return;
        if (_reduce) {
          _wait.value = 1;
          return;
        }
        _wait.duration = widget.delay;
        _wait.forward(from: 0);
      });
    } else if (!widget.revealed && oldWidget.revealed) {
      _wait.value = 0;
      _shake.value = 0;
    }
  }

  @override
  void dispose() {
    _wait.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([_wait, _shake]),
      builder: (context, _) {
        final showResult =
            widget.revealed && _wait.status == AnimationStatus.completed;
        final dx = !_reduce && showResult && !widget.transition.isValid
            ? math.sin(_shake.value * math.pi * 5) * 6 * (1 - _shake.value)
            : 0.0;
        final Widget icon = !showResult
            ? const Icon(Icons.arrow_forward, color: BrandColors.bark, size: 18)
            : widget.transition.isValid
            ? MarkGlyph(
                kind: MarkKind.check,
                size: 18,
                color: BrandColors.forest,
                strokeWidth: 2.6,
                semanticLabel: l10n.transitionOkShort,
              )
            : MarkGlyph(
                kind: MarkKind.cross,
                size: 18,
                color: BrandColors.error,
                strokeWidth: 2.6,
                semanticLabel: l10n.transitionBadShort,
              );
        final marker = KeyedSubtree(
          key: Key('transition-${widget.from}-${widget.to}'),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!widget.compact)
                Text(
                  '${widget.from} → ${widget.to}',
                  style: onest(
                    fontSize: 12,
                    weight: FontWeight.w600,
                    color: showResult
                        ? (widget.transition.isValid
                              ? BrandColors.forest
                              : BrandColors.error)
                        : BrandColors.bark,
                    height: 1.2,
                  ),
                ),
              if (!widget.compact) const SizedBox(width: 2),
              icon,
            ],
          ),
        );
        return Transform.translate(
          offset: Offset(dx, 0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (!constraints.maxWidth.isFinite) return marker;
              return FittedBox(fit: BoxFit.scaleDown, child: marker);
            },
          ),
        );
      },
    );
  }
}
