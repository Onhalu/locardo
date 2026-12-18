import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Card width for the pyramid (and the 2-card row, which uses the same width)
/// so the question, the cards and the round answers share one viewport.
class CardMetrics {
  const CardMetrics({required this.cardWidth, required this.horizontalPadding});

  final double cardWidth;
  final double horizontalPadding;

  double get cardHeight => cardWidth * 3 / 2;

  /// Horizontal room kept for the arrow between two cards.
  static const markerSlot = 36.0;

  /// Gap under a card plus the order badge.
  static const badgeBlock = 24.0;

  /// Gap between the two pyramid rows, where the diagonal markers sit.
  static const markerBand = 20.0;

  /// Breathing room under the question, above the cards.
  static const questionGap = 20.0;

  /// Room between the cards and the circular answers.
  static const answerGap = 24.0;

  static const answerSize = 64.0;

  static double paddingFor(double viewportWidth) =>
      viewportWidth < 600 ? 8.0 : 16.0;

  /// [questionHeight] is the laid-out question (or result banner stand-in).
  /// [bodyHeight] is the scaffold body, already below the app bar and above
  /// the footer.
  static CardMetrics forBody({
    required double viewportWidth,
    required double bodyWidth,
    required double bodyHeight,
    required double questionHeight,
  }) {
    final horizontalPadding = paddingFor(viewportWidth);
    final innerWidth = math.max(
      80.0,
      math.min(bodyWidth, 1120) - horizontalPadding * 2,
    );
    // Top pad 4 + question + gaps + 64 px answers + bottom pad 8,
    // plus 4 px so a one-pixel measurement miss cannot overflow.
    const verticalChrome = 4 + questionGap + answerGap + answerSize + 8 + 4;
    final areaHeight = math.max(
      72.0,
      bodyHeight - questionHeight - verticalChrome,
    );
    return _fit(
      viewportWidth: viewportWidth,
      areaWidth: innerWidth,
      areaHeight: areaHeight,
      horizontalPadding: horizontalPadding,
    );
  }

  static CardMetrics _fit({
    required double viewportWidth,
    required double areaWidth,
    required double areaHeight,
    required double horizontalPadding,
  }) {
    final chrome = badgeBlock * 2 + markerBand;
    final available = math.max(48.0, areaHeight - chrome);
    var cardWidth = available / 3;
    final markerReserve = areaWidth >= 720 ? 88.0 : markerSlot;
    final maxByWidth = (areaWidth - markerReserve) / 2;
    if (maxByWidth.isFinite && maxByWidth > 0) {
      cardWidth = math.min(cardWidth, maxByWidth);
    }
    final cap = viewportWidth >= 1100
        ? 248.0
        : viewportWidth >= 760
        ? 224.0
        : viewportWidth >= 600
        ? 200.0
        : 188.0;
    cardWidth = math.min(cardWidth, cap);
    final heightLimit = available / 3;
    if (heightLimit.isFinite && heightLimit > 0) {
      cardWidth = math.min(cardWidth, heightLimit);
    }
    cardWidth = math.max(64.0, cardWidth);
    return CardMetrics(
      cardWidth: cardWidth,
      horizontalPadding: horizontalPadding,
    );
  }
}

/// Height of the question line as it will actually wrap.
double measureQuestionHeight({
  required String question,
  required double maxWidth,
  required TextScaler textScaler,
}) {
  final painter = TextPainter(
    text: TextSpan(text: question, style: questionTextStyle),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: 2,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
  final height = painter.height;
  painter.dispose();
  return height;
}

TextStyle get questionTextStyle =>
    onest(fontSize: 20, weight: FontWeight.w700, height: 1.2);
