import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/mark_glyph.dart';

/// Side-by-side miniature card pairs that show a legal and an illegal link.
///
/// Page 2 teaches the Z and V codes; these diagrams use those codes so a
/// player can see a west-to-east step versus a return west.
class HowToLinkExamples extends StatelessWidget {
  const HowToLinkExamples({super.key, required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('how-to-link-examples'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.howToCard2ExamplesHeading,
          style: onestHeading(fontSize: 16, weight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _LinkExampleCard(
                key: const Key('how-to-link-correct'),
                ok: true,
                leftZone: 1,
                leftElevation: 2,
                rightZone: 3,
                rightElevation: 3,
                label: l10n.answerCorrect,
                reason: l10n.howToCard2CorrectReason,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _LinkExampleCard(
                key: const Key('how-to-link-incorrect'),
                ok: false,
                leftZone: 3,
                leftElevation: 1,
                rightZone: 2,
                rightElevation: 1,
                label: l10n.answerIncorrect,
                reason: l10n.howToCard2IncorrectReason,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LinkExampleCard extends StatelessWidget {
  const _LinkExampleCard({
    super.key,
    required this.ok,
    required this.leftZone,
    required this.leftElevation,
    required this.rightZone,
    required this.rightElevation,
    required this.label,
    required this.reason,
  });

  final bool ok;
  final int leftZone;
  final int leftElevation;
  final int rightZone;
  final int rightElevation;
  final String label;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final markColor = ok ? BrandColors.answerYes : BrandColors.terracotta;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: BrandColors.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ok
              ? BrandColors.answerYes.withValues(alpha: 0.45)
              : BrandColors.terracotta.withValues(alpha: 0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
        child: Column(
          children: [
            SizedBox(
              height: 64,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 188),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MiniCodeCard(
                          zone: leftZone,
                          elevation: leftElevation,
                        ),
                      ),
                      SizedBox(
                        width: 26,
                        child: CustomPaint(
                          painter: _LinkArrowPainter(
                            crossed: !ok,
                            color: ok
                                ? BrandColors.forest
                                : BrandColors.terracotta,
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                      Expanded(
                        child: _MiniCodeCard(
                          zone: rightZone,
                          elevation: rightElevation,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: markColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: MarkGlyph(
                      kind: ok ? MarkKind.check : MarkKind.cross,
                      size: 12,
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: onest(
                      fontSize: 14,
                      weight: FontWeight.w800,
                      color: markColor,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              reason,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: onest(fontSize: 12, height: 1.2, color: BrandColors.bark),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCodeCard extends StatelessWidget {
  const _MiniCodeCard({required this.zone, required this.elevation});

  final int zone;
  final int elevation;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: BrandColors.neutral,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: BrandColors.forest, width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Expanded(
              child: _CodeBadge(code: 'Z$zone', fill: BrandColors.sage),
            ),
            const SizedBox(height: 3),
            Expanded(
              child: _CodeBadge(code: 'V$elevation', fill: BrandColors.beige),
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeBadge extends StatelessWidget {
  const _CodeBadge({required this.code, required this.fill});

  final String code;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          code,
          style: onest(fontSize: 13, weight: FontWeight.w800, height: 1.1),
        ),
      ),
    );
  }
}

class _LinkArrowPainter extends CustomPainter {
  const _LinkArrowPainter({required this.crossed, required this.color});

  final bool crossed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(2, y), Offset(size.width - 8, y), paint);

    final tipX = size.width - 2;
    final head = Path()
      ..moveTo(tipX, y)
      ..lineTo(tipX - 8, y - 5)
      ..lineTo(tipX - 8, y + 5)
      ..close();
    canvas.drawPath(head, Paint()..color = color);

    if (crossed) {
      final slash = Paint()
        ..color = color
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      final cx = size.width / 2;
      canvas.drawLine(Offset(cx - 4.5, y - 6), Offset(cx + 4.5, y + 6), slash);
    }
  }

  @override
  bool shouldRepaint(_LinkArrowPainter old) =>
      old.crossed != crossed || old.color != color;
}
