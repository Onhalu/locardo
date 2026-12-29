import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../domain/challenge_generator.dart';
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
        SizedBox(width: metrics.pairGap),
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
