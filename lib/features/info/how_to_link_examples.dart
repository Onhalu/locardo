import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/mark_glyph.dart';

/// Real Locardo places used by the page-2 connection examples.
///
/// Codes come from `karetni_vyslap_karty.json` and must stay in lockstep with
/// that catalog. The game accepts a link when `right.Z >= left.Z` and the
/// elevation bands differ by at most one.
class HowToExamplePlace {
  const HowToExamplePlace({
    required this.id,
    required this.name,
    required this.zone,
    required this.elevation,
  });

  final int id;
  final String name;
  final int zone;
  final int elevation;

  String get assetPath => 'assets/cards/c${id.toString().padLeft(3, '0')}.webp';
}

const howToCorrectFrom = HowToExamplePlace(
  id: 43,
  name: 'Milešovka',
  zone: 1,
  elevation: 2,
);
const howToCorrectTo = HowToExamplePlace(
  id: 74,
  name: 'Sněžka',
  zone: 3,
  elevation: 3,
);
const howToIncorrectFrom = HowToExamplePlace(
  id: 40,
  name: 'Lysá hora',
  zone: 4,
  elevation: 3,
);
const howToIncorrectTo = HowToExamplePlace(
  id: 4,
  name: 'Bezděz',
  zone: 2,
  elevation: 2,
);

/// Two real-place connections: a legal eastward climb and a return west.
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
        const SizedBox(height: 4),
        _LinkExampleCard(
          key: const Key('how-to-link-correct'),
          ok: true,
          from: howToCorrectFrom,
          to: howToCorrectTo,
          label: l10n.answerCorrect,
          reason: l10n.howToCard2CorrectReason,
        ),
        const SizedBox(height: 4),
        _LinkExampleCard(
          key: const Key('how-to-link-incorrect'),
          ok: false,
          from: howToIncorrectFrom,
          to: howToIncorrectTo,
          label: l10n.answerIncorrect,
          reason: l10n.howToCard2IncorrectReason,
        ),
      ],
    );
  }
}

class _LinkExampleCard extends StatelessWidget {
  const _LinkExampleCard({
    super.key,
    required this.ok,
    required this.from,
    required this.to,
    required this.label,
    required this.reason,
  });

  final bool ok;
  final HowToExamplePlace from;
  final HowToExamplePlace to;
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
        padding: const EdgeInsets.fromLTRB(8, 5, 8, 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 210),
                    child: _MiniPlaceCard(place: from),
                  ),
                ),
                SizedBox(
                  width: 28,
                  height: 52,
                  child: CustomPaint(
                    painter: _LinkArrowPainter(
                      crossed: !ok,
                      color: ok ? BrandColors.forest : BrandColors.terracotta,
                    ),
                  ),
                ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 210),
                    child: _MiniPlaceCard(place: to),
                  ),
                ),
                const SizedBox(width: 8),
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
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$label · $reason',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: onest(
                fontSize: 12,
                weight: FontWeight.w700,
                color: markColor,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniPlaceCard extends ConsumerWidget {
  const _MiniPlaceCard({required this.place});

  final HowToExamplePlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(gameDataProvider).cards;
    final match = cards.where((c) => c.id == place.id);
    final name = match.isEmpty
        ? place.name
        : match.first.localizedName(
            Localizations.localeOf(context).languageCode,
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: BrandColors.neutral,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: BrandColors.forest, width: 1.4),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(5, 4, 5, 4),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              height: 40,
              child: Image.asset(
                place.assetPath,
                fit: BoxFit.contain,
                color: BrandColors.forest,
                colorBlendMode: BlendMode.srcIn,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: onest(
                      fontSize: 12,
                      weight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Z${place.zone} · V${place.elevation}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: onest(
                      fontSize: 12,
                      weight: FontWeight.w700,
                      color: BrandColors.bark,
                      height: 1.1,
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
