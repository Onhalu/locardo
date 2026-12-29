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
        final borderWidth = math.max(2.0, width * 0.022);
        final innerRadius = math.max(0.0, width * 0.035);
        final inset = width * 0.012;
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
      filterQuality: FilterQuality.high,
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
    this.detail = false,
  });

  final GameCard card;

  /// Shows the short caption. The playing card leaves it off so the drawing
  /// can fill the face; the detail dialog opts in.
  final bool? forceCaption;
  final bool showTypeName;

  /// Larger type icon and title, for [CardDetailDialog].
  final bool detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CardFrame(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final showCaption =
              forceCaption == true &&
              (card
                      .localizedSubtitle(
                        Localizations.localeOf(context).languageCode,
                      )
                      ?.isNotEmpty ??
                  false);
          final large = width >= 220;
          final nameSize = detail
              ? 16.0
              : (width * 0.072).clamp(12.0, large ? 22.0 : 15.0);
          final idSize = (width * 0.068).clamp(12.0, large ? 18.0 : 14.0);
          final iconSize = detail
              ? 30.0
              : (width * 0.14).clamp(20.0, large ? 36.0 : 24.0);
          final artInset = math.max(2.0, width * 0.012);

          return Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          artInset,
                          artInset,
                          artInset,
                          0,
                        ),
                        child: CardIllustration(card: card),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: BrandColors.neutral.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          child: Text(
                            '#${card.id}',
                            style: onest(
                              fontSize: idSize,
                              weight: FontWeight.w600,
                              color: BrandColors.bark,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(6, 2, 6, detail ? 8 : 5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CardTypeIcon(
                          type: card.type,
                          size: iconSize,
                          semanticLabel: showTypeName
                              ? null
                              : l10n.typeName(card.type),
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            card.localizedName(
                              Localizations.localeOf(context).languageCode,
                            ),
                            textAlign: TextAlign.start,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: onestHeading(
                              fontSize: nameSize,
                              weight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (showCaption) ...[
                      const SizedBox(height: 2),
                      Text(
                        card.localizedSubtitle(
                          Localizations.localeOf(context).languageCode,
                        )!,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: onest(
                          fontSize: 12,
                          color: BrandColors.bark,
                          height: 1.2,
                        ),
                      ),
                    ],
                    if (showTypeName) ...[
                      const SizedBox(height: 1),
                      Text(
                        l10n.typeName(card.type),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: onest(
                          fontSize: 12,
                          weight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ],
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
          return FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: width,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (width >= 180) ...[
                      Text(
                        card.localizedName(
                          Localizations.localeOf(context).languageCode,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: onestHeading(
                          fontSize: math.max(13, width * 0.075),
                          weight: FontWeight.w700,
                          height: 1.2,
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
                      card.localizedRegion(
                        Localizations.localeOf(context).languageCode,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: onest(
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
                      style: onest(
                        fontSize: labelSize,
                        weight: FontWeight.w500,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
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
        style: onest(fontSize: fontSize, weight: FontWeight.w800, height: 1.2),
      ),
    );
  }
}
