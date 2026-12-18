import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/game_card.dart';
import '../../l10n/app_localizations.dart';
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
    final cardWidth = [
      media.width - 32,
      media.height * 2 / 3 - 140,
      360.0,
    ].reduce(math.min).clamp(140.0, 360.0);
    final czechFact = Localizations.localeOf(context).languageCode != 'cs';

    return Dialog(
      key: const Key('card-detail-dialog'),
      backgroundColor: BrandColors.neutral,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: media.height - 48,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                key: const Key('card-detail-close'),
                tooltip: l10n.cardDetailClose,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: BrandColors.forest),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: Column(
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: AspectRatio(
                        aspectRatio: cardAspectRatio,
                        child: revealed && _showBack
                            ? CardBackFace(card: widget.card)
                            : CardFrontFace(
                                card: widget.card,
                                forceCaption: true,
                                showTypeName: true,
                              ),
                      ),
                    ),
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
                              onPressed: () => setState(() => _showBack = true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Z${widget.card.zone} ${l10n.zoneName(widget.card.zone)}',
                        textAlign: TextAlign.center,
                        style: jakarta(fontSize: 16, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.cardRegion(widget.card.region),
                        textAlign: TextAlign.center,
                        style: jakarta(fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'V${widget.card.elevation}'
                        '${widget.card.elevationMeters == null ? '' : ' · ${l10n.elevationMeters(widget.card.elevationMeters!)}'}',
                        textAlign: TextAlign.center,
                        style: jakarta(fontSize: 15, weight: FontWeight.w600),
                      ),
                      if (widget.card.fact != null) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Text(
                              l10n.cardFactTitle,
                              style: playfair(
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
                                  style: jakarta(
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
                          style: jakarta(fontSize: 15, height: 1.4),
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
                                  jakarta(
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
            ),
          ],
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
              style: jakarta(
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
