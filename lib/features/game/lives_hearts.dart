import 'package:material_ui/material_ui.dart';

import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';

/// Remaining-life hearts drawn as vectors so iOS Safari does not depend on
/// MaterialIcons font glyphs.
class LivesHearts extends StatelessWidget {
  const LivesHearts({super.key, required this.lives, required this.maxLives});

  final int lives;
  final int maxLives;

  static const heartSize = 26.0;
  static const gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      label: l10n.livesSemantics(lives, maxLives),
      child: DecoratedBox(
        key: const Key('lives-hearts'),
        decoration: BoxDecoration(
          color: BrandColors.cream.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: BrandColors.forest.withValues(alpha: 0.28)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < maxLives; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                _HeartGlyph(
                  key: Key(
                    i < lives ? 'life-heart-filled-$i' : 'life-heart-empty-$i',
                  ),
                  filled: i < lives,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HeartGlyph extends StatelessWidget {
  const _HeartGlyph({super.key, required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: LivesHearts.heartSize,
      height: LivesHearts.heartSize,
      child: CustomPaint(painter: _HeartPainter(filled: filled)),
    );
  }
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter({required this.filled});

  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _heartPath(size);
    if (filled) {
      canvas.drawPath(
        path,
        Paint()
          ..color = BrandColors.answerYes
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = BrandColors.forest
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeJoin = StrokeJoin.round
          ..isAntiAlias = true,
      );
      return;
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = BrandColors.sage.withValues(alpha: 0.28)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = BrandColors.bark.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );
  }

  Path _heartPath(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.50, h * 0.90)
      ..cubicTo(w * 0.08, h * 0.64, w * 0.02, h * 0.34, w * 0.26, h * 0.20)
      ..cubicTo(w * 0.40, h * 0.12, w * 0.50, h * 0.26, w * 0.50, h * 0.38)
      ..cubicTo(w * 0.50, h * 0.26, w * 0.60, h * 0.12, w * 0.74, h * 0.20)
      ..cubicTo(w * 0.98, h * 0.34, w * 0.92, h * 0.64, w * 0.50, h * 0.90)
      ..close();
  }

  @override
  bool shouldRepaint(covariant _HeartPainter oldDelegate) =>
      oldDelegate.filled != filled;
}
