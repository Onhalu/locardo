import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/mark_glyph.dart';
import 'how_to_link_examples.dart';

/// Three paper cards that teach the game. Neighbours peek in, and the
/// chevrons, dots, counter and arrow keys all move the same page.
class HowToCarousel extends StatefulWidget {
  const HowToCarousel({super.key});

  @override
  State<HowToCarousel> createState() => _HowToCarouselState();
}

class _HowToCarouselState extends State<HowToCarousel> {
  static const _pages = 3;

  late final PageController _controller = PageController(viewportFraction: 0.9);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) {
    final next = page.clamp(0, _pages - 1);
    if (next == _index) return;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      _GoalCard(l10n: l10n),
      _CodesCard(l10n: l10n),
      _RulesCard(l10n: l10n),
    ];
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _go(_index - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _go(_index + 1),
      },
      child: Focus(
        autofocus: true,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  PageView.builder(
                    key: const Key('how-to-carousel'),
                    controller: _controller,
                    itemCount: _pages,
                    onPageChanged: (index) => setState(() => _index = index),
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
                      child: _PaperCard(child: pages[index]),
                    ),
                  ),
                  Positioned(
                    left: 2,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _ChevronButton(
                        key: const Key('how-to-prev'),
                        tooltip: l10n.howToPrev,
                        icon: Icons.chevron_left,
                        enabled: _index > 0,
                        onPressed: () => _go(_index - 1),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 2,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _ChevronButton(
                        key: const Key('how-to-next'),
                        tooltip: l10n.howToNext,
                        icon: Icons.chevron_right,
                        enabled: _index < _pages - 1,
                        onPressed: () => _go(_index + 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages; i++)
                    _PageDot(
                      key: Key('how-to-dot-$i'),
                      selected: i == _index,
                      onPressed: () => _go(i),
                    ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.howToPage(_index + 1, _pages),
                    style: onest(
                      fontSize: 14,
                      weight: FontWeight.w700,
                      height: 1.2,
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

class _ChevronButton extends StatelessWidget {
  const _ChevronButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: enabled ? onPressed : null,
      icon: Icon(icon),
      iconSize: 32,
      color: BrandColors.forest,
      disabledColor: BrandColors.bark.withValues(alpha: 0.35),
      style: IconButton.styleFrom(
        backgroundColor: BrandColors.neutral,
        minimumSize: const Size(44, 44),
        side: const BorderSide(color: BrandColors.beige, width: 1.5),
      ),
    );
  }
}

class _PageDot extends StatelessWidget {
  const _PageDot({super.key, required this.selected, required this.onPressed});

  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: selected ? 12 : 10,
            height: selected ? 12 : 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? BrandColors.forest : BrandColors.beige,
            ),
          ),
        ),
      ),
    );
  }
}

class _PaperCard extends StatelessWidget {
  const _PaperCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: BrandColors.neutral,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BrandColors.forest, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: BrandColors.neutral,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: BrandColors.beige, width: 3),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _CardScroll extends StatelessWidget {
  const _CardScroll({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = constraints.maxWidth < 520 ? 16.0 : 28.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(pad, 20, pad, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        );
      },
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: onestHeading(fontSize: 28, weight: FontWeight.w700, height: 1.2),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return _CardScroll(
      children: [
        _CardTitle(l10n.howToCard1Title),
        const SizedBox(height: 22),
        const _RoundSketch(),
        const SizedBox(height: 22),
        Text(l10n.howToCard1Goal, style: onest(fontSize: 20, height: 1.45)),
        const SizedBox(height: 20),
        Text(
          l10n.howToCard1FlowTitle,
          style: onestHeading(fontSize: 24, weight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(l10n.howToCard1Flow, style: onest(fontSize: 20, height: 1.45)),
      ],
    );
  }
}

class _RoundSketch extends StatelessWidget {
  const _RoundSketch();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: BrandColors.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: BrandColors.beige),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _MiniPaper(),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.arrow_forward,
                    color: BrandColors.forest,
                    size: 32,
                  ),
                ),
                _MiniPaper(),
              ],
            ),
            SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RoundMark(yes: true),
                SizedBox(width: 36),
                _RoundMark(yes: false),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniPaper extends StatelessWidget {
  const _MiniPaper();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 150,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: BrandColors.neutral,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: BrandColors.forest, width: 1.5),
      ),
      child: Column(
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: BrandColors.sage.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Center(
                child: Icon(
                  Icons.landscape_outlined,
                  size: 28,
                  color: BrandColors.forest,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(height: 4, color: BrandColors.beige),
          const SizedBox(height: 3),
          Container(
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            color: BrandColors.beige,
          ),
        ],
      ),
    );
  }
}

class _RoundMark extends StatelessWidget {
  const _RoundMark({required this.yes});

  final bool yes;

  @override
  Widget build(BuildContext context) {
    final color = yes ? BrandColors.answerYes : BrandColors.error;
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Center(
        child: MarkGlyph(
          kind: yes ? MarkKind.check : MarkKind.cross,
          size: 36,
          color: Colors.white,
          strokeWidth: 4,
        ),
      ),
    );
  }
}

class _CodesCard extends StatelessWidget {
  const _CodesCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final zones = [
      (
        code: 'Z1',
        name: l10n.zone1,
        regions: l10n.howToZone1Regions,
        fill: BrandColors.mapZ1,
      ),
      (
        code: 'Z2',
        name: l10n.zone2,
        regions: l10n.howToZone2Regions,
        fill: BrandColors.mapZ2,
      ),
      (
        code: 'Z3',
        name: l10n.zone3,
        regions: l10n.howToZone3Regions,
        fill: BrandColors.mapZ3,
      ),
      (
        code: 'Z4',
        name: l10n.zone4,
        regions: l10n.howToZone4Regions,
        fill: BrandColors.mapZ4,
      ),
    ];
    return LayoutBuilder(
      key: const Key('how-to-card-2'),
      builder: (context, constraints) {
        final compact =
            constraints.maxHeight < 700 || constraints.maxWidth < 420;
        final pad = compact ? 26.0 : 22.0;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            pad,
            compact ? 8 : 16,
            pad,
            compact ? 8 : 14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.howToCard2Title,
                textAlign: TextAlign.center,
                style: onestHeading(
                  fontSize: compact ? 24 : 28,
                  weight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              SizedBox(height: compact ? 4 : 12),
              Text(
                l10n.howToZonesHeading,
                style: onestHeading(
                  fontSize: compact ? 18 : 22,
                  weight: FontWeight.w700,
                ),
              ),
              SizedBox(height: compact ? 6 : 8),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < zones.length; i++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: i == 0 ? 0 : 2),
                          child: _ZonePanel(
                            code: zones[i].code,
                            name: zones[i].name,
                            regions: zones[i].regions,
                            fill: zones[i].fill,
                            first: i == 0,
                            dark: i == 3,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              _WestEastBar(west: l10n.howToWest, east: l10n.howToEast),
              SizedBox(height: compact ? 8 : 12),
              Text(
                l10n.howToElevHeading,
                style: onestHeading(
                  fontSize: compact ? 18 : 22,
                  weight: FontWeight.w700,
                ),
              ),
              SizedBox(height: compact ? 6 : 8),
              SizedBox(
                height: compact ? 140 : 132,
                child: LayoutBuilder(
                  builder: (context, elevConstraints) {
                    final stacked = elevConstraints.maxWidth < 460;
                    final bands = Column(
                      children: [
                        Expanded(
                          child: _ElevBand(
                            code: 'V3',
                            label: l10n.howToV3,
                            fill: BrandColors.mapZ4,
                            lightText: true,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: _ElevBand(
                            code: 'V2',
                            label: l10n.howToV2,
                            fill: BrandColors.mapZ2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: _ElevBand(
                            code: 'V1',
                            label: l10n.howToV1,
                            fill: BrandColors.mapZ1,
                          ),
                        ),
                      ],
                    );
                    final profile = DecoratedBox(
                      decoration: BoxDecoration(
                        color: BrandColors.cream,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: BrandColors.beige),
                      ),
                      child: CustomPaint(
                        painter: _ElevationProfilePainter(
                          lowLabel: l10n.howToMeters500,
                          highLabel: l10n.howToMeters1000,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    );
                    if (stacked) {
                      return Column(
                        children: [
                          Expanded(flex: 6, child: bands),
                          const SizedBox(height: 6),
                          Expanded(flex: 5, child: profile),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 6, child: bands),
                        const SizedBox(width: 10),
                        Expanded(flex: 5, child: profile),
                      ],
                    );
                  },
                ),
              ),
              SizedBox(height: compact ? 6 : 10),
              HowToLinkExamples(l10n: l10n),
            ],
          ),
        );
      },
    );
  }
}

class _ZonePanel extends StatelessWidget {
  const _ZonePanel({
    required this.code,
    required this.name,
    required this.regions,
    required this.fill,
    required this.first,
    required this.dark,
  });

  final String code;
  final String name;
  final String regions;
  final Color fill;
  final bool first;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final ink = dark ? BrandColors.cream : BrandColors.forest;
    return ClipPath(
      clipper: _ChevronClipper(flatStart: first),
      child: ColoredBox(
        color: fill,
        child: Padding(
          padding: EdgeInsets.fromLTRB(first ? 4 : 10, 6, 8, 6),
          child: LayoutBuilder(
            builder: (context, panel) {
              return FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: panel.maxWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: BrandColors.forest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          code,
                          style: onest(
                            fontSize: 14,
                            weight: FontWeight.w800,
                            color: BrandColors.cream,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: onest(
                          fontSize: 12,
                          weight: FontWeight.w700,
                          color: ink,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        regions,
                        textAlign: TextAlign.center,
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: onest(fontSize: 12, color: ink, height: 1.15),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChevronClipper extends CustomClipper<Path> {
  const _ChevronClipper({required this.flatStart});

  final bool flatStart;

  @override
  Path getClip(Size size) {
    final notch = math.min(16.0, size.width * 0.18);
    return Path()
      ..moveTo(flatStart ? 0 : notch, 0)
      ..lineTo(size.width - notch, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(size.width - notch, size.height)
      ..lineTo(flatStart ? 0 : notch, size.height)
      ..lineTo(flatStart ? 0 : 0, flatStart ? size.height : size.height / 2)
      ..close();
  }

  @override
  bool shouldReclip(_ChevronClipper old) => old.flatStart != flatStart;
}

class _WestEastBar extends StatelessWidget {
  const _WestEastBar({required this.west, required this.east});

  final String west;
  final String east;

  @override
  Widget build(BuildContext context) {
    final style = onest(fontSize: 14, weight: FontWeight.w800, height: 1.2);
    return Row(
      children: [
        Text(west, style: style),
        const SizedBox(width: 8),
        const Expanded(child: _ArrowRule()),
        const SizedBox(width: 8),
        Text(east, style: style),
      ],
    );
  }
}

class _ArrowRule extends StatelessWidget {
  const _ArrowRule();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14,
      child: CustomPaint(
        painter: _ArrowRulePainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ArrowRulePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final paint = Paint()
      ..color = BrandColors.forest
      ..strokeWidth = 1.6;
    const dash = 5.0;
    final end = size.width - 10;
    for (var x = 0.0; x < end; x += dash * 2) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + dash, end), y), paint);
    }
    final tip = Offset(size.width - 1, y);
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - 9, tip.dy - 5)
      ..lineTo(tip.dx - 9, tip.dy + 5)
      ..close();
    canvas.drawPath(head, Paint()..color = BrandColors.forest);
  }

  @override
  bool shouldRepaint(_ArrowRulePainter old) => false;
}

class _ElevBand extends StatelessWidget {
  const _ElevBand({
    required this.code,
    required this.label,
    required this.fill,
    this.lightText = false,
  });

  final String code;
  final String label;
  final Color fill;
  final bool lightText;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SizedBox.expand(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 36,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: BrandColors.forest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  code,
                  style: onest(
                    fontSize: 15,
                    weight: FontWeight.w800,
                    color: BrandColors.cream,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: onest(
                    fontSize: 12,
                    height: 1.2,
                    color: lightText ? BrandColors.cream : BrandColors.forest,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ElevationProfilePainter extends CustomPainter {
  _ElevationProfilePainter({required this.lowLabel, required this.highLabel});

  final String lowLabel;
  final String highLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final top = math.min(16.0, size.height * 0.18);
    final bottom = math.min(18.0, size.height * 0.2);
    double yFor(double meters) {
      final t = (meters / 1400).clamp(0.0, 1.0);
      return size.height - bottom - t * (size.height - top - bottom);
    }

    final fill = Path()
      ..moveTo(8, yFor(180))
      ..cubicTo(
        size.width * 0.22,
        yFor(420),
        size.width * 0.34,
        yFor(780),
        size.width * 0.48,
        yFor(640),
      )
      ..cubicTo(
        size.width * 0.62,
        yFor(500),
        size.width * 0.74,
        yFor(1180),
        size.width - 10,
        yFor(980),
      )
      ..lineTo(size.width - 10, size.height - 8)
      ..lineTo(8, size.height - 8)
      ..close();
    canvas.drawPath(
      fill,
      Paint()..color = BrandColors.sage.withValues(alpha: 0.35),
    );
    final ridge = Path()
      ..moveTo(8, yFor(180))
      ..cubicTo(
        size.width * 0.22,
        yFor(420),
        size.width * 0.34,
        yFor(780),
        size.width * 0.48,
        yFor(640),
      )
      ..cubicTo(
        size.width * 0.62,
        yFor(500),
        size.width * 0.74,
        yFor(1180),
        size.width - 10,
        yFor(980),
      );
    canvas.drawPath(
      ridge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = BrandColors.forest,
    );

    _dashed(canvas, size, yFor(500));
    _dashed(canvas, size, yFor(1000));
    final labelGap = math.max(12.0, size.height * 0.16);
    _label(canvas, lowLabel, Offset(8, yFor(500) - labelGap));
    _label(canvas, highLabel, Offset(8, yFor(1000) - labelGap));
  }

  void _dashed(Canvas canvas, Size size, double y) {
    final paint = Paint()
      ..color = BrandColors.bark
      ..strokeWidth = 1;
    for (var x = 8.0; x < size.width - 8; x += 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 4, size.width - 8), y),
        paint,
      );
    }
  }

  void _label(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: onest(
          fontSize: 13,
          weight: FontWeight.w700,
          color: BrandColors.bark,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(_ElevationProfilePainter old) =>
      old.lowLabel != lowLabel || old.highLabel != highLabel;
}

class _RulesCard extends StatelessWidget {
  const _RulesCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return _CardScroll(
      children: [
        _CardTitle(l10n.howToCard3Title),
        const SizedBox(height: 14),
        Text(
          l10n.howToCond1Title,
          style: onestHeading(fontSize: 21, weight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        _Pill(l10n.howToCond1Pill),
        const SizedBox(height: 8),
        Text(l10n.howToCond1Body, style: onest(fontSize: 17, height: 1.4)),
        const SizedBox(height: 8),
        _Example(
          left: 'Z1',
          right: 'Z2',
          ok: true,
          caption: l10n.howToExForward,
        ),
        _Example(left: 'Z2', right: 'Z4', ok: true, caption: l10n.howToExSkip),
        _Example(left: 'Z3', right: 'Z2', ok: false, caption: l10n.howToExBack),
        const SizedBox(height: 16),
        Text(
          l10n.howToCond2Title,
          style: onestHeading(fontSize: 21, weight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        _Pill(l10n.howToCond2Pill),
        const SizedBox(height: 8),
        Text(l10n.howToCond2Body, style: onest(fontSize: 17, height: 1.4)),
        const SizedBox(height: 8),
        _Example(left: 'V1', right: 'V2', ok: true, caption: l10n.howToExUp),
        _Example(left: 'V3', right: 'V2', ok: true, caption: l10n.howToExDown),
        _Example(left: 'V1', right: 'V3', ok: false, caption: l10n.howToExJump),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            color: BrandColors.forest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              l10n.howToBothRules,
              textAlign: TextAlign.center,
              style: onest(
                fontSize: 18,
                weight: FontWeight.w700,
                color: BrandColors.cream,
                height: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: BrandColors.forest,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            text,
            style: onest(
              fontSize: 15,
              weight: FontWeight.w700,
              color: BrandColors.cream,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _Example extends StatelessWidget {
  const _Example({
    required this.left,
    required this.right,
    required this.ok,
    required this.caption,
  });

  final String left;
  final String right;
  final bool ok;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final mark = ok ? BrandColors.answerYes : BrandColors.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          _CodeChip(left),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Icon(
              Icons.arrow_forward,
              size: 18,
              color: BrandColors.forest,
            ),
          ),
          _CodeChip(right),
          const SizedBox(width: 8),
          MarkGlyph(
            kind: ok ? MarkKind.check : MarkKind.cross,
            size: 24,
            color: mark,
            strokeWidth: 3,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(caption, style: onest(fontSize: 15, height: 1.25)),
          ),
        ],
      ),
    );
  }
}

class _CodeChip extends StatelessWidget {
  const _CodeChip(this.code);

  final String code;

  @override
  Widget build(BuildContext context) {
    final zone = code.startsWith('Z');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: zone ? BrandColors.sage : BrandColors.beige,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        code,
        style: onest(fontSize: 16, weight: FontWeight.w800, height: 1.2),
      ),
    );
  }
}
