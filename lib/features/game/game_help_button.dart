import 'package:material_ui/material_ui.dart';

import '../../core/theme/brand_colors.dart';

/// Vector info button beside the lives that opens How to play.
class GameHelpButton extends StatelessWidget {
  const GameHelpButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  static const touchSize = 48.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: touchSize,
      height: touchSize,
      child: IconButton(
        tooltip: label,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(
          width: touchSize,
          height: touchSize,
        ),
        style: IconButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(touchSize, touchSize),
          maximumSize: const Size(touchSize, touchSize),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: const SizedBox(
          width: 40,
          height: 40,
          child: CustomPaint(painter: _InfoPainter()),
        ),
      ),
    );
  }
}

class _InfoPainter extends CustomPainter {
  const _InfoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final center = size.center(Offset.zero);
    final fill = Paint()
      ..color = BrandColors.cream.withValues(alpha: 0.92)
      ..isAntiAlias = true;
    canvas.drawCircle(center, side / 2, fill);

    final stroke = Paint()
      ..color = BrandColors.forest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawCircle(center, side / 2 - 1, stroke);
    canvas.drawLine(
      Offset(center.dx, size.height * 0.45),
      Offset(center.dx, size.height * 0.71),
      stroke..strokeWidth = 2.6,
    );
    canvas.drawCircle(
      Offset(center.dx, size.height * 0.29),
      1.8,
      Paint()
        ..color = BrandColors.forest
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _InfoPainter oldDelegate) => false;
}
