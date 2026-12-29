import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/game_card.dart';
import '../../l10n/app_localizations.dart';
import 'card_detail_dialog.dart';
import 'card_face.dart';

/// A location card that flips to its back once [revealed] becomes true.
///
/// The back is built only after the flip passes its midpoint, so hidden
/// attributes are never in the tree before the player answers. Card [index]
/// waits `index * 80 ms` before turning.
class FlipCard extends StatefulWidget {
  const FlipCard({
    super.key,
    required this.card,
    required this.position,
    required this.index,
    required this.revealed,
    required this.duration,
    required this.roundKey,
  });

  final GameCard card;
  final int position;
  final int index;
  final bool revealed;
  final Duration duration;
  final String roundKey;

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

  bool _reduce = false;
  Duration _stagger = Duration.zero;
  Duration _turn = const Duration(milliseconds: 420);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncDuration();
  }

  @override
  void didUpdateWidget(FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncDuration();
    if (widget.revealed && !oldWidget.revealed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.revealed) return;
        _controller.forward(from: 0);
      });
    } else if (!widget.revealed && oldWidget.revealed) {
      _controller.value = 0;
    }
  }

  void _syncDuration() {
    _reduce = MediaQuery.disableAnimationsOf(context);
    _stagger = _reduce
        ? Duration.zero
        : Duration(milliseconds: widget.index * 80);
    _turn = _reduce ? const Duration(milliseconds: 120) : widget.duration;
    final total = _stagger + _turn;
    _controller.duration = total == Duration.zero
        ? const Duration(milliseconds: 1)
        : total;
  }

  double get _flipT {
    final total = math.max(1, _controller.duration?.inMilliseconds ?? 1);
    final elapsed = _controller.value * total;
    final turn = math.max(1, _turn.inMilliseconds);
    return ((elapsed - _stagger.inMilliseconds) / turn).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openDetail() {
    showDialog<void>(
      context: context,
      barrierColor: BrandColors.forest.withValues(alpha: 0.40),
      builder: (context) =>
          CardDetailDialog(card: widget.card, roundKey: widget.roundKey),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label:
          '${l10n.cardSemantics(widget.position, widget.card.localizedName(Localizations.localeOf(context).languageCode))}, ${l10n.typeName(widget.card.type)}',
      hint: l10n.cardDetailHint,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Focus(
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                (event.logicalKey == LogicalKeyboardKey.enter ||
                    event.logicalKey == LogicalKeyboardKey.space)) {
              _openDetail();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _openDetail,
            child: AspectRatio(
              aspectRatio: cardAspectRatio,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = Curves.easeOutCubic.transform(_flipT);
                  final showBack = widget.revealed && t >= 0.5;
                  final face = showBack
                      ? CardBackFace(card: widget.card)
                      : CardFrontFace(card: widget.card);
                  if (_reduce) {
                    final opacity = showBack
                        ? ((t - 0.5) / 0.5).clamp(0.0, 1.0)
                        : 1.0;
                    return Opacity(opacity: opacity, child: face);
                  }
                  final lift = 1 + 0.04 * math.sin(t * math.pi);
                  return Transform(
                    key: Key('flip-transform-${widget.position}'),
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0012)
                      ..rotateY(t * math.pi),
                    child: Transform.scale(
                      scale: lift,
                      child: showBack
                          ? Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.rotationY(math.pi),
                              child: face,
                            )
                          : face,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
