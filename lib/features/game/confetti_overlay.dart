import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/brand_colors.dart';

/// Full-screen confetti burst. Ignores pointers so answers stay tappable.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, required this.burstId});

  /// Increment to fire a new burst. `0` keeps the overlay idle.
  final int burstId;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  static const _palette = <Color>[
    BrandColors.forest,
    BrandColors.shellFill,
    BrandColors.gold,
    BrandColors.terracotta,
    BrandColors.cream,
    BrandColors.sage,
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  List<_Particle> _particles = const [];
  int _seenBurst = 0;

  @override
  void didUpdateWidget(ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.burstId != oldWidget.burstId && widget.burstId > 0) {
      _fire();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.burstId > 0 && widget.burstId != _seenBurst) {
      _fire();
    }
  }

  void _fire() {
    _seenBurst = widget.burstId;
    if (MediaQuery.disableAnimationsOf(context)) {
      _particles = const [];
      _controller.value = 1;
      return;
    }
    final rng = math.Random(widget.burstId * 997);
    _particles = [
      for (var i = 0; i < 72; i++) _Particle.burst(rng, _palette),
    ];
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_particles.isEmpty || _controller.isDismissed) {
            return const SizedBox.expand();
          }
          return CustomPaint(
            key: const Key('confetti-overlay'),
            painter: _ConfettiPainter(
              particles: _particles,
              t: Curves.easeOutCubic.transform(_controller.value),
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.spin,
    required this.color,
    required this.rect,
  });

  factory _Particle.burst(math.Random rng, List<Color> palette) {
    final angle = -math.pi / 2 + (rng.nextDouble() - 0.5) * 1.6;
    final speed = 0.55 + rng.nextDouble() * 0.85;
    return _Particle(
      x: 0.5 + (rng.nextDouble() - 0.5) * 0.18,
      y: 0.28 + rng.nextDouble() * 0.08,
      vx: math.cos(angle) * speed,
      vy: math.sin(angle) * speed,
      size: 5 + rng.nextDouble() * 7,
      spin: (rng.nextDouble() - 0.5) * 10,
      color: palette[rng.nextInt(palette.length)],
      rect: rng.nextBool(),
    );
  }

  final double x;
  final double y;
  final double vx;
  final double vy;
  final double size;
  final double spin;
  final Color color;
  final bool rect;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.particles, required this.t});

  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = (1 - t).clamp(0.0, 1.0);
    for (final p in particles) {
      final dx = (p.x + p.vx * t) * size.width;
      final dy = (p.y + p.vy * t + 1.15 * t * t) * size.height;
      final paint = Paint()..color = p.color.withValues(alpha: 0.25 + 0.75 * fade);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.spin * t);
      if (p.rect) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.55,
            ),
            const Radius.circular(1.2),
          ),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, p.size * 0.38, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.particles != particles;
}
