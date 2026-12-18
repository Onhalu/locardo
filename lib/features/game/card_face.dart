import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/game_card.dart';
import '../../l10n/app_localizations.dart';
import 'card_type_icon.dart';

/// Portrait card, width : height = 2 : 3.
const cardAspectRatio = 2 / 3;

/// Flat paper card: neutral surface, forest frame, no shadow.
class CardFrame extends StatelessWidget {
  const CardFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final outerRadius = width * 0.06;
        final borderWidth = math.max(1.5, width * 0.04);
        final innerRadius = math.max(0.0, width * 0.035);
        final inset = width * 0.02;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: BrandColors.neutral,
            borderRadius: BorderRadius.circular(outerRadius),
            border: Border.all(color: BrandColors.forest, width: borderWidth),
          ),
          child: Padding(
            padding: EdgeInsets.all(borderWidth + inset),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(innerRadius),
              child: ColoredBox(color: BrandColors.neutral, child: child),
            ),
          ),
        );
      },
    );
  }
}

class CardIllustration extends StatelessWidget {
  const CardIllustration({super.key, required this.card});

  final GameCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Image.asset(
      card.assetPath,
      fit: BoxFit.contain,
      color: BrandColors.forest,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) => Semantics(
        label: l10n.imageMissing,
        child: Center(child: CardTypeIcon(type: card.type, size: 48)),
      ),
    );
  }
}

/// Face of a location card. Never shows zone, elevation, region or the fact.
class CardFrontFace extends StatelessWidget {
  const CardFrontFace({
    super.key,
    required this.card,
    this.forceCaption,
    this.showTypeName = false,
  });

  final GameCard card;

  /// Null shows the caption only when the card is at least 180 px wide.
  final bool? forceCaption;
  final bool showTypeName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardFrame(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final showCaption =
              (forceCaption ?? width >= 180) &&
              (card.caption?.isNotEmpty ?? false);
          final nameSize = (width * 0.09).clamp(13.0, 22.0);
          final captionSize = (width * 0.065).clamp(12.0, 14.0);
          final idSize = (width * 0.07).clamp(12.0, 16.0);
          final iconSize = math.max(16.0, width * 0.12);
          final imageHeight = constraints.maxHeight * 0.55;

          return Stack(
            children: [
              Column(
                children: [
                  SizedBox(
                    height: imageHeight,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        width * 0.04,
                        idSize + 2,
                        width * 0.04,
                        2,
                      ),
                      child: CardIllustration(card: card),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            card.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: playfair(
                              fontSize: nameSize,
                              weight: FontWeight.w600,
                              height: 1.1,
                            ),
                          ),
                          if (showCaption) ...[
                            const SizedBox(height: 2),
                            Text(
                              card.caption!,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: jakarta(
                                fontSize: captionSize,
                                color: BrandColors.bark,
                                height: 1.15,
                              ),
                            ),
                          ],
                          SizedBox(height: math.max(2, width * 0.02)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CardTypeIcon(
                                type: card.type,
                                size: iconSize,
                                semanticLabel: showTypeName
                                    ? null
                                    : l10n.typeName(card.type),
                              ),
                              if (showTypeName) ...[
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    l10n.typeName(card.type),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: jakarta(
                                      fontSize: math.max(12, captionSize),
                                      weight: FontWeight.w600,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Text(
                  '#${card.id}',
                  style: jakarta(
                    fontSize: idSize,
                    weight: FontWeight.w600,
                    color: BrandColors.bark,
                    height: 1,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Revealed back: zone and elevation badges, with the region and metres on
/// the card surface under the badges.
class CardBackFace extends StatelessWidget {
  const CardBackFace({super.key, required this.card});

  final GameCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardFrame(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final badgeWidth = width * 0.78;
          final badgeHeight = badgeWidth * 260 / 540;
          final codeSize = math.max(20.0, badgeHeight * 0.42);
          final labelSize = math.max(12.0, width * 0.075);
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.04),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (width >= 180) ...[
                  Text(
                    card.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: playfair(
                      fontSize: math.max(12, width * 0.07),
                      weight: FontWeight.w600,
                      height: 1.05,
                    ),
                  ),
                  SizedBox(height: width * 0.03),
                ],
                _ValueBadge(
                  key: ValueKey('zone-badge-${card.id}'),
                  code: 'Z${card.zone}',
                  fill: BrandColors.sage,
                  width: badgeWidth,
                  height: badgeHeight,
                  fontSize: codeSize,
                ),
                const SizedBox(height: 4),
                Text(
                  card.region,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: jakarta(
                    fontSize: labelSize,
                    weight: FontWeight.w500,
                    height: 1.1,
                  ),
                ),
                SizedBox(height: width * 0.04),
                _ValueBadge(
                  key: ValueKey('elevation-badge-${card.id}'),
                  code: 'V${card.elevation}',
                  fill: BrandColors.beige,
                  width: badgeWidth,
                  height: badgeHeight,
                  fontSize: codeSize,
                ),
                const SizedBox(height: 4),
                Text(
                  card.elevationMeters == null
                      ? l10n.elevationName(card.elevation)
                      : l10n.elevationMeters(card.elevationMeters!),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: jakarta(
                    fontSize: labelSize,
                    weight: FontWeight.w500,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ValueBadge extends StatelessWidget {
  const _ValueBadge({
    super.key,
    required this.code,
    required this.fill,
    required this.width,
    required this.height,
    required this.fontSize,
  });

  final String code;
  final Color fill;
  final double width;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(height * 0.15),
      ),
      child: Text(
        code,
        style: jakarta(fontSize: fontSize, weight: FontWeight.w800, height: 1),
      ),
    );
  }
}
