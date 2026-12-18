import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/game_card.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/mark_glyph.dart';
import 'card_face.dart';
import 'game_controller.dart';
import 'open_link.dart';

/// Enlarged card. Before the answer only the front is shown. After the
/// answer the zone, elevation, region, metres and the Czech fact appear.
class CardDetailDialog extends ConsumerStatefulWidget {
  const CardDetailDialog({
    super.key,
    required this.card,
    required this.roundKey,
  });

  final GameCard card;
  final String roundKey;

  @override
  ConsumerState<CardDetailDialog> createState() => _CardDetailDialogState();
}

class _CardDetailDialogState extends ConsumerState<CardDetailDialog> {
  bool _showBack = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(gameControllerProvider);
    final sameRound = state.challenge.key == widget.roundKey;
    final revealed = sameRound && state.phase != GamePhase.deciding;
    if (!sameRound) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
    }
    final media = MediaQuery.sizeOf(context);
    final czechFact = Localizations.localeOf(context).languageCode != 'cs';
    final dialogWidth = math.min(520.0, media.width - 32);
    final verticalChrome = revealed ? 220.0 : 88.0;
    final cardWidth = [
      dialogWidth - 48,
      math.max(120.0, media.height - verticalChrome) * cardAspectRatio,
      400.0,
    ].reduce(math.min);

    final card = SizedBox(
      width: cardWidth,
      child: AspectRatio(
        aspectRatio: cardAspectRatio,
        child: revealed && _showBack
            ? CardBackFace(card: widget.card)
            : CardFrontFace(
                card: widget.card,
                forceCaption: true,
                showTypeName: true,
                detail: true,
              ),
      ),
    );

    return Dialog(
      key: const Key('card-detail-dialog'),
      alignment: Alignment.center,
      backgroundColor: BrandColors.neutral,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: dialogWidth,
          maxHeight: media.height - 48,
        ),
        child: SingleChildScrollView(
          child: SizedBox(
            width: dialogWidth,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 52, 24, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(child: card),
                      if (revealed) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _FaceToggle(
                                label: l10n.cardFaceFront,
                                selected: !_showBack,
                                onPressed: () =>
                                    setState(() => _showBack = false),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _FaceToggle(
                                label: l10n.cardFaceBack,
                                selected: _showBack,
                                onPressed: () =>
                                    setState(() => _showBack = true),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Z${widget.card.zone} ${l10n.zoneName(widget.card.zone)}',
                          textAlign: TextAlign.center,
                          style: onest(fontSize: 16, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.cardRegion(widget.card.region),
                          textAlign: TextAlign.center,
                          style: onest(fontSize: 15),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'V${widget.card.elevation}'
                          '${widget.card.elevationMeters == null ? '' : ' · ${l10n.elevationMeters(widget.card.elevationMeters!)}'}',
                          textAlign: TextAlign.center,
                          style: onest(fontSize: 15, weight: FontWeight.w600),
                        ),
                        if (widget.card.fact != null) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Text(
                                l10n.cardFactTitle,
                                style: onestHeading(
                                  fontSize: 20,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              if (czechFact) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: BrandColors.beige,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    l10n.cardFactLanguage,
                                    style: onest(
                                      fontSize: 12,
                                      weight: FontWeight.w600,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.card.fact!,
                            locale: const Locale('cs'),
                            style: onest(fontSize: 15, height: 1.4),
                          ),
                        ],
                        if (widget.card.wikiUrl != null) ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () =>
                                  openExternalLink(widget.card.wikiUrl!),
                              child: Text(
                                l10n.cardWiki,
                                style:
                                    onest(
                                      fontSize: 15,
                                      weight: FontWeight.w600,
                                    ).copyWith(
                                      decoration: TextDecoration.underline,
                                      decorationColor: BrandColors.forest,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                Positioned(
                  top: 2,
                  right: 2,
                  child: IconButton(
                    key: const Key('card-detail-close'),
                    tooltip: l10n.cardDetailClose,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const MarkGlyph(
                      kind: MarkKind.cross,
                      size: 22,
                      color: BrandColors.forest,
                      strokeWidth: 2.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FaceToggle extends StatelessWidget {
  const _FaceToggle({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? BrandColors.forest : BrandColors.neutral,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: BrandColors.forest, width: 1.5),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: onest(
                fontSize: 14,
                weight: FontWeight.w600,
                color: selected ? BrandColors.cream : BrandColors.forest,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
