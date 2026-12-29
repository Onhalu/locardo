import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';

/// Card width for a round so the question, the cards and the answers share
/// one viewport. Two-card rows and the three-card pyramid are fitted
/// separately: a pair can be much wider than a pyramid of the same height.
class CardMetrics {
  const CardMetrics({
    required this.cardWidth,
    required this.horizontalPadding,
    required this.pairGap,
  });

  final double cardWidth;
  final double horizontalPadding;

  /// Space between the two cards of a pair (the transition marker) or between
  /// the top cards of the pyramid.
  final double pairGap;

  double get cardHeight => cardWidth * 3 / 2;

  /// Gap under a card plus the order badge (2 px gap + 22 px badge).
  static const badgeBlock = 24.0;

  /// Gap between the two pyramid rows, where the diagonal markers sit.
  static const markerBand = 12.0;

  /// Breathing room under the question, above the cards.
  static const questionGap = 12.0;

  /// Room between the cards and the circular answers.
  static const answerGap = 16.0;

  static const answerSize = 64.0;

  /// Padding under the app bar, above the question.
  static const topPadding = 16.0;

  /// Padding under the answer buttons, above the footer.
  static const bottomPadding = 12.0;

  static bool isDesktop(double viewportWidth) => viewportWidth >= 800;

  static double paddingFor(double viewportWidth) =>
      viewportWidth < 600 ? 8.0 : (isDesktop(viewportWidth) ? 12.0 : 16.0);

  static double topPaddingFor(double viewportWidth) =>
      isDesktop(viewportWidth) ? 8.0 : topPadding;

  static double bottomPaddingFor(double viewportWidth) =>
      isDesktop(viewportWidth) ? 8.0 : bottomPadding;

  /// Narrow phones have no room beside centered answers for both the lives
  /// and the help button.
  static bool narrowBottomControls(double viewportWidth) => viewportWidth < 480;

  /// On taller narrow phones the lives and help get their own row underneath
  /// the centered answers. On shorter ones the answers shift left to preserve
  /// space for the cards.
  static bool stackedBottomControls(double viewportWidth, double bodyHeight) =>
      narrowBottomControls(viewportWidth) && bodyHeight >= 620;

  /// Space reserved below the answer buttons.
  static double decidingBottomPaddingFor(
    double viewportWidth,
    double bodyHeight,
  ) => stackedBottomControls(viewportWidth, bodyHeight)
      ? 68.0
      : bottomPaddingFor(viewportWidth);

  static double questionGapFor(double viewportWidth) =>
      isDesktop(viewportWidth) ? 8.0 : questionGap;

  static double answerGapFor(double viewportWidth) =>
      isDesktop(viewportWidth) ? 10.0 : answerGap;

  /// [questionHeight] is the laid-out question.
  /// [bodyHeight] is the scaffold body, already below the app bar and above
  /// the footer. [cardCount] is 2 for a row and 3 for a pyramid.
  static CardMetrics forBody({
    required double viewportWidth,
    required double bodyWidth,
    required double bodyHeight,
    required double questionHeight,
    required int cardCount,
  }) {
    final horizontalPadding = paddingFor(viewportWidth);
    final innerWidth = math.max(80.0, bodyWidth - horizontalPadding * 2);
    // Question + the padding and gaps around the centered cards and the
    // 64 px answers, plus 4 px so a one-pixel measurement miss cannot overflow.
    final verticalChrome =
        topPaddingFor(viewportWidth) +
        questionGapFor(viewportWidth) +
        answerGapFor(viewportWidth) +
        answerSize +
        decidingBottomPaddingFor(viewportWidth, bodyHeight) +
        4;
    final areaHeight = math.max(
      72.0,
      bodyHeight - questionHeight - verticalChrome,
    );
    return _fit(
      viewportWidth: viewportWidth,
      areaWidth: innerWidth,
      areaHeight: areaHeight,
      horizontalPadding: horizontalPadding,
      cardCount: cardCount,
    );
  }

  /// Smaller cards for the desktop reveal so the summary and map stay on
  /// screen under the flipped row.
  static CardMetrics forReveal({
    required double viewportWidth,
    required double bodyWidth,
    required double areaHeight,
    required int cardCount,
  }) {
    final horizontalPadding = paddingFor(viewportWidth);
    final innerWidth = math.max(80.0, bodyWidth - horizontalPadding * 2);
    return _fit(
      viewportWidth: viewportWidth,
      areaWidth: innerWidth,
      areaHeight: math.max(72.0, areaHeight),
      horizontalPadding: horizontalPadding,
      cardCount: cardCount,
      reveal: true,
    );
  }

  static CardMetrics _fit({
    required double viewportWidth,
    required double areaWidth,
    required double areaHeight,
    required double horizontalPadding,
    required int cardCount,
    bool reveal = false,
  }) {
    final pyramid = cardCount >= 3;
    final desktop = isDesktop(viewportWidth);
    final pairGap = pyramid
        ? (desktop ? 16.0 : 10.0)
        : (viewportWidth < 600 ? 28.0 : (desktop ? 48.0 : 56.0));
    final byWidth = (areaWidth - pairGap) / 2;
    final double byHeight;
    if (pyramid) {
      final rowsChrome = badgeBlock * 2 + markerBand;
      byHeight = (areaHeight - rowsChrome) / 3;
    } else {
      byHeight = (areaHeight - badgeBlock) / 1.5;
    }
    var cardWidth = math.min(byWidth, byHeight);
    if (!cardWidth.isFinite || cardWidth <= 0) cardWidth = 64;
    // Desktop monitors get a higher ceiling so line-art stays large and
    // readable. A short window (the 800×700 reveal) still keeps a pair
    // from filling the whole deciding area. Phones stay width-limited.
    // 1280×800 leaves just under 520 px of card area after chrome, so the
    // short-window cap must not fire on a full desktop monitor.
    final cap = reveal
        ? (pyramid ? (desktop ? 108.0 : 88.0) : (desktop ? 148.0 : 120.0))
        : pyramid
        ? (desktop ? 340.0 : 260.0)
        : viewportWidth >= 600 && viewportWidth < 1100 && areaHeight < 520
        ? 112.0
        : (desktop ? 520.0 : 360.0);
    cardWidth = math.min(cardWidth, cap);
    return CardMetrics(
      cardWidth: cardWidth,
      horizontalPadding: horizontalPadding,
      pairGap: pairGap,
    );
  }
}

const questionHintGap = 4.0;

/// Height of the question line as it will actually wrap.
double measureQuestionHeight({
  required String question,
  required double maxWidth,
  required TextScaler textScaler,
  String? hint,
}) {
  final painter = TextPainter(
    text: TextSpan(text: question, style: questionTextStyle),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: 2,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
  if (hint != null) {
    final displayed = displayQuestionHint(
      hint: hint,
      maxWidth: maxWidth,
      textScaler: textScaler,
    );
    final hintPainter = TextPainter(
      text: TextSpan(text: displayed, style: questionHintStyle),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout(maxWidth: maxWidth);
    final height = painter.height + questionHintGap + hintPainter.height;
    painter.dispose();
    hintPainter.dispose();
    return height;
  }
  final height = painter.height;
  painter.dispose();
  return height;
}

TextStyle get questionTextStyle =>
    onest(fontSize: 20, weight: FontWeight.w700, height: 1.2);

/// Breaks a wrapped hint at the comma between its two rules.
String displayQuestionHint({
  required String hint,
  required double maxWidth,
  required TextScaler textScaler,
}) {
  final painter = TextPainter(
    text: TextSpan(text: hint, style: questionHintStyle),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
    maxLines: 1,
  )..layout(maxWidth: maxWidth);
  final wraps = painter.didExceedMaxLines;
  painter.dispose();
  final comma = hint.indexOf(', ');
  if (!wraps || comma < 0) return hint;
  return hint.replaceFirst(', ', ',\n');
}

TextStyle get questionHintStyle =>
    onest(fontSize: 14, color: BrandColors.bark, height: 1.25);
