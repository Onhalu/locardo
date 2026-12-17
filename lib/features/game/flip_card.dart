import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/game_card.dart';
import '../../l10n/app_localizations.dart';

const cardAspectRatio = 0.62;

/// A location card that flips to its back once [revealed] becomes true.
///
/// The back (with zone and elevation) is only built after the flip passes
/// its midpoint, so hidden attributes are never in the widget tree before the
/// player answers.
class FlipCard extends StatefulWidget {
  const FlipCard({
    super.key,
    required this.card,
    required this.position,
    required this.revealed,
    required this.hasLocalImage,
    required this.duration,
  });

  final GameCard card;
  final int position;
  final bool revealed;
  final bool hasLocalImage;
  final Duration duration;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: widget.revealed ? 1 : 0,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : widget.duration;
  }

  @override
  void didUpdateWidget(FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.revealed && !oldWidget.revealed) {
      _controller.forward();
    } else if (!widget.revealed && oldWidget.revealed) {
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.cardSemantics(widget.position, widget.card.name),
      child: AspectRatio(
        aspectRatio: cardAspectRatio,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_controller.value);
            final showBack = widget.revealed && t >= 0.5;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(t * pi),
              child: showBack
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(pi),
                      child: _CardBack(card: widget.card),
                    )
                  : _CardFront(
                      card: widget.card,
                      hasLocalImage: widget.hasLocalImage,
                    ),
            );
          },
        ),
      ),
    );
  }
}

double _fontScale(double width) => (width / 190).clamp(0.6, 1.2);

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, this.color, this.borderColor});

  final Widget child;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor ?? scheme.outlineVariant,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            offset: Offset(0, 3),
            color: Color(0x33000000),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(12), child: child),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({required this.card, required this.hasLocalImage});

  final GameCard card;
  final bool hasLocalImage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = _fontScale(constraints.maxWidth);
        return _CardShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(6 * scale),
                  child: _CardImage(card: card, hasLocalImage: hasLocalImage),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  8 * scale,
                  2,
                  8 * scale,
                  4 * scale,
                ),
                child: Text(
                  card.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                    fontSize: 15 * scale,
                    height: 1.15,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 8 * scale),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      typeIcon(card.type),
                      size: 16 * scale,
                      color: Colors.black54,
                    ),
                    SizedBox(width: 4 * scale),
                    Flexible(
                      child: Text(
                        l10n.typeName(card.type),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 12 * scale,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CardImage extends StatelessWidget {
  const _CardImage({required this.card, required this.hasLocalImage});

  final GameCard card;
  final bool hasLocalImage;

  @override
  Widget build(BuildContext context) {
    Widget placeholder(
      BuildContext context, [
      Object? error,
      StackTrace? stack,
    ]) => Semantics(
      label: AppLocalizations.of(context).imageMissing,
      child: Center(
        child: Icon(typeIcon(card.type), size: 48, color: Colors.black26),
      ),
    );

    if (hasLocalImage) {
      return Image.asset(
        card.assetPath,
        fit: BoxFit.contain,
        errorBuilder: placeholder,
      );
    }
    final url = card.imageUrl;
    if (url == null) return placeholder(context);
    return Image.network(
      url,
      fit: BoxFit.contain,
      // The image host sends no CORS headers; fall back to an <img> element.
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorBuilder: placeholder,
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({required this.card});

  final GameCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = zoneColor(card.zone);
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = _fontScale(constraints.maxWidth);
        TextStyle style(double size, {FontWeight? weight, Color? color}) =>
            TextStyle(
              fontSize: size * scale,
              fontWeight: weight,
              color: color ?? Colors.black87,
              height: 1.15,
            );
        return _CardShell(
          color: Color.alphaBlend(color.withValues(alpha: 0.12), Colors.white),
          borderColor: color,
          child: Padding(
            padding: EdgeInsets.all(8 * scale),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  card.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: style(13, weight: FontWeight.w700),
                ),
                const Spacer(),
                _Badge(code: 'Z${card.zone}', color: color, scale: scale),
                SizedBox(height: 4 * scale),
                Text(
                  l10n.zoneName(card.zone),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: style(12),
                ),
                const Spacer(),
                _Badge(
                  code: 'V${card.elevation}',
                  color: Colors.blueGrey,
                  scale: scale,
                ),
                SizedBox(height: 4 * scale),
                Text(
                  l10n.elevationName(card.elevation),
                  textAlign: TextAlign.center,
                  style: style(12),
                ),
                if (card.elevationMeters != null)
                  Text(
                    l10n.elevationMeters(card.elevationMeters!),
                    textAlign: TextAlign.center,
                    style: style(11, color: Colors.black54),
                  ),
                const Spacer(),
                Text(
                  l10n.cardRegion(card.region),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: style(11, color: Colors.black54),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.code, required this.color, required this.scale});

  final String code;
  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 4 * scale),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      code,
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 20 * scale,
      ),
    ),
  );
}
