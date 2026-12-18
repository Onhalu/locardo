import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';

/// App-bar streak. Pops once when [score] increases after a correct answer.
class StreakChip extends StatefulWidget {
  const StreakChip({super.key, required this.score, required this.label});

  final int score;
  final String label;

  @override
  State<StreakChip> createState() => _StreakChipState();
}

class _StreakChipState extends State<StreakChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  @override
  void didUpdateWidget(StreakChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.score > oldWidget.score &&
        !MediaQuery.disableAnimationsOf(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pop,
      builder: (context, child) {
        final scale = 1 + 0.12 * math.sin(_pop.value * math.pi);
        return Transform.scale(scale: scale, child: child);
      },
      child: Text(
        widget.label,
        style: jakartaFigures(
          fontSize: 19,
          weight: FontWeight.w700,
          color: BrandColors.cream,
        ),
      ),
    );
  }
}
