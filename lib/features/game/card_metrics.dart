import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Card width chosen so the question, a 3-card pyramid and the round answers
/// fit in the viewport together. A 2-card row uses the same width.
class CardMetrics {
  const CardMetrics({required this.cardWidth, required this.horizontalPadding});

  final double cardWidth;
  final double horizontalPadding;

  double get cardHeight => cardWidth * 3 / 2;

  /// Horizontal room kept for the arrow between two cards.
  static const markerSlot = 28.0;

  /// Vertical block under a card: a 2 px gap plus the order badge.
  static const badgeBlock = 20.0;

  /// Gap between the two pyramid rows, where the diagonal markers sit.
  static const markerBand = 22.0;

  static CardMetrics of(MediaQueryData mq) {
    final width = mq.size.width;
    final height = mq.size.height;
    final scale = mq.textScaler.scale(1);
    final horizontalPadding = width < 600 ? 8.0 : 16.0;
    // Worst case: the question wraps to two lines. minHeight is 56.
    final questionHeight = math.max(56.0, 22 * scale * 1.25 * 2);
    final badge = badgeBlock * math.max(1.0, scale);
    const answers = 64.0;
    const scrollPad = 6.0;
    const gaps = 6.0;
    const safety = 8.0;
    final chrome =
        kToolbarHeight +
        mq.padding.vertical +
        scrollPad +
        questionHeight +
        gaps +
        badge * 2 +
        markerBand +
        answers +
        safety;
    final available = math.max(180.0, height - chrome);
    var cardWidth = available / 3; // two card heights at 2:3 → width = height * 2/3, and height*2 = available, so width = available/3
    final maxByWidth = (width - horizontalPadding * 2 - markerSlot - 4) / 2;
    cardWidth = math.min(cardWidth, maxByWidth);
    final cap = width >= 760
        ? 200.0
        : width >= 600
        ? 184.0
        : 168.0;
    cardWidth = cardWidth.clamp(120.0, cap);
    return CardMetrics(
      cardWidth: cardWidth,
      horizontalPadding: horizontalPadding,
    );
  }
}
